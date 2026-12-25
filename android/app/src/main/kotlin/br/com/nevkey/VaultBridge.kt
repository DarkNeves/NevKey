package br.com.nevkey

import android.app.Activity
import android.content.ContentResolver
import android.content.Intent
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import android.provider.DocumentsContract
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.security.KeyStore
import java.util.concurrent.Executor
import java.util.concurrent.Executors
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

internal class VaultBridge(private val activity: Activity) {
    private val database = VaultDatabase(activity.applicationContext)
    private val worker = Executors.newSingleThreadExecutor()
    private val documentWorker = Executors.newSingleThreadExecutor()
    private var documentBusy = false
    private var picker: MethodChannel.Result? = null
    private var exportBytes: ByteArray? = null
    private var prompt: CancellationSignal? = null

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "read" -> work(result) { database.read() }
            "create" -> work(result) {
                database.create(call.argument<ByteArray>("header")!!, call.argument<ByteArray>("snapshot")!!)
                null
            }
            "snapshot" -> write("snapshot", call, result)
            "header" -> write("header", call, result)
            "biometrics" -> write("biometric", call, result)
            "biometricAvailable" -> result.success(available())
            "biometricWrap" -> authenticate(call.arguments as ByteArray, true, result)
            "biometricUnwrap" -> authenticate(call.arguments as ByteArray, false, result)
            "biometricCancel" -> { prompt?.cancel(); result.success(null) }
            "biometricDelete" -> work(result) { keyStore().deleteEntry(KEY_ALIAS); null }
            "export", "import" -> pick(call.arguments as? ByteArray, result)
            else -> result.notImplemented()
        }
    }

    private fun write(column: String, call: MethodCall, result: MethodChannel.Result) =
        work(result) { database.update(column, call.arguments as? ByteArray); null }

    private fun work(
        result: MethodChannel.Result,
        executor: Executor = worker,
        onComplete: (() -> Unit)? = null,
        job: () -> Any?,
    ) {
        executor.execute {
            val outcome = try {
                Result.success(job())
            } catch (error: Exception) {
                Result.failure(error)
            }
            activity.runOnUiThread {
                onComplete?.invoke()
                outcome.fold(result::success) { result.error("vault_io", null, null) }
            }
        }
    }

    private fun available(): Boolean =
        Build.VERSION.SDK_INT >= 30 &&
            activity.getSystemService(BiometricManager::class.java)
                ?.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG) ==
            BiometricManager.BIOMETRIC_SUCCESS

    private fun keyStore() = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }

    private fun authenticate(data: ByteArray, wrapping: Boolean, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 30 || !available() || prompt != null) {
            data.fill(0)
            result.error("biometric_unavailable", null, null)
            return
        }
        try {
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            if (wrapping) {
                check(data.size == 32)
                val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
                generator.init(KeyGenParameterSpec.Builder(KEY_ALIAS,
                    KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .setRandomizedEncryptionRequired(true)
                    .setKeySize(256)
                    .setUserAuthenticationRequired(true)
                    .setUserAuthenticationParameters(0, KeyProperties.AUTH_BIOMETRIC_STRONG)
                    .setInvalidatedByBiometricEnrollment(true)
                    .build())
                cipher.init(Cipher.ENCRYPT_MODE, generator.generateKey())
            } else {
                check(data.size == 60)
                val key = keyStore().getKey(KEY_ALIAS, null) as SecretKey
                cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, data, 0, 12))
            }
            val signal = CancellationSignal()
            prompt = signal
            val executor = activity.mainExecutor
            BiometricPrompt.Builder(activity)
                .setTitle(activity.getString(R.string.vault_biometric_title))
                .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_STRONG)
                .setNegativeButton(activity.getString(R.string.vault_biometric_cancel), executor) { _, _ ->
                    if (prompt === signal) {
                        prompt = null
                        data.fill(0)
                        result.error("biometric_cancelled", null, null)
                    }
                }
                .build()
                .authenticate(BiometricPrompt.CryptoObject(cipher), signal, executor,
                    object : BiometricPrompt.AuthenticationCallback() {
                        override fun onAuthenticationSucceeded(auth: BiometricPrompt.AuthenticationResult) {
                            if (prompt !== signal) return
                            prompt = null
                            try {
                                val confirmed = checkNotNull(auth.cryptoObject?.cipher)
                                val value = if (wrapping) {
                                    confirmed.iv + confirmed.doFinal(data)
                                } else {
                                    confirmed.doFinal(data, 12, data.size - 12)
                                }
                                result.success(value)
                                if (!wrapping) value.fill(0)
                            } catch (_: Exception) {
                                result.error("biometric_invalid", null, null)
                            } finally {
                                data.fill(0)
                            }
                        }

                        override fun onAuthenticationError(code: Int, message: CharSequence) {
                            if (prompt !== signal) return
                            prompt = null
                            data.fill(0)
                            result.error("biometric_cancelled", null, null)
                        }
                    })
        } catch (_: Exception) {
            prompt = null
            data.fill(0)
            result.error("biometric_invalid", null, null)
        }
    }

    @Suppress("DEPRECATION")
    private fun pick(bytes: ByteArray?, result: MethodChannel.Result) {
        if (picker != null || documentBusy || (bytes != null && bytes.size > MAX_FILE)) {
            result.error("vault_file", null, null)
            return
        }
        val intent = if (bytes == null) {
            Intent(Intent.ACTION_OPEN_DOCUMENT).setType("*/*")
        } else {
            Intent(Intent.ACTION_CREATE_DOCUMENT).setType("application/octet-stream")
                .putExtra(Intent.EXTRA_TITLE, "NevKey-backup.nevkey")
        }
        picker = result
        exportBytes = bytes
        try {
            activity.startActivityForResult(intent.addCategory(Intent.CATEGORY_OPENABLE), REQUEST)
        } catch (_: Exception) {
            picker = null
            exportBytes = null
            result.error("vault_file", null, null)
        }
    }

    fun activityResult(request: Int, status: Int, data: Intent?): Boolean {
        if (request != REQUEST) return false
        val reply = picker ?: return true
        val bytes = exportBytes
        picker = null
        exportBytes = null
        val uri = data?.data
        if (status != Activity.RESULT_OK || uri == null) {
            reply.success(if (bytes == null) null else false)
            return true
        }
        documentBusy = true
        work(reply, documentWorker, onComplete = { documentBusy = false }) {
            check(uri.scheme == ContentResolver.SCHEME_CONTENT)
            check(DocumentsContract.isDocumentUri(activity, uri))
            if (bytes != null) {
                checkNotNull(activity.contentResolver.openOutputStream(uri, "rwt")).use { it.write(bytes) }
                true
            } else {
                checkNotNull(activity.contentResolver.openInputStream(uri)).use { input ->
                    val output = ByteArrayOutputStream()
                    val buffer = ByteArray(8192)
                    while (true) {
                        val count = input.read(buffer)
                        if (count < 0) break
                        check(output.size() + count <= MAX_FILE)
                        output.write(buffer, 0, count)
                    }
                    output.toByteArray()
                }
            }
        }
        return true
    }

    fun close() {
        prompt?.cancel()
        worker.execute { database.close() }
        worker.shutdown()
        documentWorker.shutdownNow()
    }

    private companion object {
        const val REQUEST = 4903
        const val KEY_ALIAS = "nevkey.biometric.v1"
        const val MAX_FILE = 17 * 1024 * 1024
    }
}

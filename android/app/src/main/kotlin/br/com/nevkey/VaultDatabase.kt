package br.com.nevkey

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteDatabaseCorruptException
import android.database.sqlite.SQLiteOpenHelper

internal class VaultDatabase(context: Context) :
    SQLiteOpenHelper(context, "nevkey.db", null, 2, {
        throw SQLiteDatabaseCorruptException("Vault requires recovery")
    }) {

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL("CREATE TABLE vault (id INTEGER PRIMARY KEY CHECK(id = 1), header BLOB NOT NULL, snapshot BLOB NOT NULL, biometric BLOB)")
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        check(oldVersion == 1 && newVersion == 2)
        db.execSQL("ALTER TABLE vault ADD COLUMN biometric BLOB")
    }

    fun read(): Map<String, ByteArray>? {
        val db = readableDatabase
        db.beginTransactionNonExclusive()
        try {
            val row = db.rawQuery(
                "SELECT header, length(snapshot), biometric FROM vault WHERE id = 1", null,
            ).use {
                if (!it.moveToFirst()) null else {
                    val size = it.getInt(1)
                    check(size in 28..MAX_SNAPSHOT)
                    buildMap<String, ByteArray> {
                        put("header", it.getBlob(0))
                        put("snapshot", readSnapshot(db, size))
                        if (!it.isNull(2)) put("biometrics", it.getBlob(2))
                    }
                }
            }
            db.setTransactionSuccessful()
            return row
        } finally {
            db.endTransaction()
        }
    }

    private fun readSnapshot(db: SQLiteDatabase, size: Int): ByteArray {
        val snapshot = ByteArray(size)
        for (offset in 0 until size step CHUNK_SIZE) {
            val count = minOf(size - offset, CHUNK_SIZE)
            db.rawQuery(
                "SELECT substr(snapshot, ?, ?) FROM vault WHERE id = 1",
                arrayOf((offset + 1).toString(), count.toString()),
            ).use {
                check(it.moveToFirst())
                val chunk = it.getBlob(0)
                check(chunk.size == count)
                chunk.copyInto(snapshot, offset)
            }
        }
        return snapshot
    }

    fun create(header: ByteArray, snapshot: ByteArray) {
        writableDatabase.insertOrThrow("vault", null, ContentValues().apply {
            put("id", 1)
            put("header", header)
            put("snapshot", snapshot)
        })
    }

    fun update(column: String, bytes: ByteArray?) {
        check(column in setOf("header", "snapshot", "biometric"))
        val rows = writableDatabase.update("vault", ContentValues().apply {
            if (bytes == null) putNull(column) else put(column, bytes)
        }, "id = 1", null)
        check(rows == 1)
    }

    private companion object {
        const val CHUNK_SIZE = 256 * 1024
        const val MAX_SNAPSHOT = 12 * 1024 * 1024 + 28
    }
}

<p align="center">
  <img src="docs/branding/banner-en.png" alt="NevKey, an offline password vault for Android" width="960">
</p>

<p align="center">
  <strong>A personal vault for your passwords and credentials.</strong><br>
  Android · local storage · Brazilian Portuguese interface
</p>

<p align="center">
  <a href="https://github.com/DarkNeves/NevKey/releases"><img src="docs/branding/download-en.png" alt="Download NevKey" width="168"></a>
  <br>Distribution edition 1.3.0 (build 27) · <a href="README.md" lang="pt-BR">Português</a>
</p>

> The distribution edition uses Lucide icons in its catalog. The personal edition 1.3.0 (build 28), with 818 local logos, is kept separate. The download button opens the releases page. The gallery shows build 23. Version 1.3.0 updates the app and keeps these reference images.

## See NevKey

<p align="center">
  <img src="docs/media/cofre-en.png" alt="Unlock screen, light vault and a credential in the carousel" width="960">
</p>

[View the complete gallery](docs/screenshots/README.md)

## Features

- Organize accounts by service, category or favorite. Find credentials with local search, a list or a card carousel. The service catalog uses Lucide icons and works offline.
- Add accounts using service templates or custom fields. Read details and copy individual fields on demand.
- Generate passwords, control auto-lock and use strong biometrics when available.
- Export and restore encrypted backups. Choose a theme, set a custom HEX accent and personalize the Android launcher icon.

## Security and privacy

Credentials live in Android's private app storage and are encrypted with AES-256-GCM. The master password uses Argon2id for key derivation. Android Keystore protects the material needed for biometric unlocking when enabled. The vault works offline and logo lookups are optional. There is no remote master password recovery. Keep your encrypted backup and its password separately.

[Security](SECURITY.md) · [Privacy notice](docs/PRIVACY.md) · [Terms of use](docs/TERMS.md) · [Privacy contact](docs/PRIVACY.md#direitos-e-contato) · [Backup and recovery](docs/BACKUP-RECOVERY.md)

## Installation

The release APK is for **ARM64** (`arm64-v8a`) devices running **Android 7.0 or later** (API 24). Vault biometrics require Android 11 or later and a supported strong biometric method.

1. When the release is available, download the ARM64 APK and compare its SHA-256 with the release notes.
2. Open the APK on Android and allow installation from that source if prompted.
3. When updating a distribution-edition installation already using NevKey's permanent signing certificate, install over the existing version to preserve its data.

For installations that predate signing rotation, follow the [signing and recovery procedure](docs/SIGNING.md).

## Project and credits

Built by [**Dark Neves**](https://github.com/DarkNeves) with Flutter and Dart. [Streak, by InlitX](https://github.com/InlitX/streak), is a reference for presentation, motion and personalization.

Original code is covered by the [MIT License](LICENSE). Fonts, icons and trademarks follow their [third-party notices and terms](docs/THIRD-PARTY.md).

[Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Architecture](docs/ARCHITECTURE.md) · [Design system](docs/DESIGN_SYSTEM.md)

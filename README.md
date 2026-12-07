# NevKey

NevKey é um gerenciador de senhas e cofre digital offline para Android, escrito em Flutter e Dart, com interface em português brasileiro.

**Etapa 05 · identidade visual do cofre.** Crie a senha mestra, desbloqueie o cofre vazio e adicione contas. Os dados são armazenados de forma criptografada no Android. Em Segurança do cofre, configure biometria forte, bloqueio automático e backup manual. O Cofre oferece detalhes centralizados, acesso rápido aos favoritos, formulários por serviço e personalização de tema. A entrada usa uma composição vetorial local e a cápsula acompanha a seleção de forma contínua. Com biometria forte habilitada, o Android pode solicitá-la automaticamente ao abrir o cofre. Use dados fictícios enquanto a revisão independente estiver pendente.

## Executar no Android

A fundação usa Flutter 3.50.2 stable, Dart 3.14.2, Gradle 9.5.0, AGP 9.3.1, SDK 36 e NDK 28.2.13676358. O Gradle do projeto usa o wrapper. No ambiente validado, o Flutter e o Gradle usaram o JBR 25.0.2 do Android Studio. O código Android compila com alvo Java 17.

```powershell
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter devices
flutter run -d <id-do-dispositivo>
```

O APK de desenvolvimento fica em `build/app/outputs/flutter-apk/app-debug.apk`. Para instalá-lo independentemente do Flutter, use `adb -s <id-do-dispositivo> install -r build/app/outputs/flutter-apk/app-debug.apk`. O aplicativo aparece como **NevKey Dev**.

A instalação das ferramentas e a resolução inicial das dependências do projeto precisam de rede. O cofre, o catálogo, o gerador e o backup em pasta local funcionam offline.

O backend Android de preferências está fixado em `shared_preferences_android 2.4.28`. A versão 2.5.5 parou a inicialização no Samsung porque o APK debug não incluiu `libdartjni.so`. Valide a abertura no aparelho antes de remover essa restrição.

## Documentação

- [Modelos de cadastro e fontes](docs/SERVICE_TEMPLATES.md)
- [Arquitetura](docs/ARCHITECTURE.md)
- [Design system](docs/DESIGN_SYSTEM.md)
- [Segurança](docs/SECURITY.md)
- [Roadmap](docs/ROADMAP.md)
- [Validação](docs/VALIDATION.md)
- [Histórico](CHANGELOG.md)
- [Orientações para mudanças no código](AGENTS.md)

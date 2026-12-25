<p align="center">
  <img src="docs/branding/banner.png" alt="NevKey, cofre de senhas offline para Android" width="960">
</p>

<p align="center">
  <strong>Um cofre pessoal para suas senhas e credenciais.</strong><br>
  Android · armazenamento local · interface em português brasileiro
</p>

<p align="center">
  <a href="https://github.com/DarkNeves/NevKey/releases"><img src="docs/branding/download-pt.png" alt="Baixar NevKey" width="168"></a>
  <br>Edição de distribuição 1.3.0 (build 27) · <a href="README.en.md" lang="en">English</a>
</p>

> A edição de distribuição usa ícones Lucide no catálogo. A edição pessoal 1.3.0 (build 28), com 818 logotipos locais, permanece separada. O botão leva ao índice de releases. A galeria documenta o build 23. A versão 1.3.0 atualiza o app e conserva essas imagens de referência.

## Veja o NevKey

<p align="center">
  <img src="docs/media/cofre.png" alt="Desbloqueio, cofre em tema claro e credencial no carrossel" width="960">
</p>

[Ver a galeria completa](docs/screenshots/README.md)

## O que você pode fazer

- Organize contas por serviço, categoria ou favorito. Encontre credenciais com busca local, lista ou carrossel. O catálogo usa ícones Lucide e funciona offline.
- Cadastre contas com modelos de serviço ou campos personalizados. Consulte os detalhes e copie campos sob demanda.
- Gere senhas, configure bloqueio automático e use biometria forte quando disponível.
- Exporte e restaure backups criptografados. Defina seu tema, escolha um acento por HEX e personalize o ícone do Android.

## Segurança e privacidade

As credenciais ficam no armazenamento privado do Android, cifradas com AES-256-GCM. A senha mestra usa Argon2id para derivação de chave. O Android Keystore protege o material necessário ao desbloqueio biométrico quando o recurso está habilitado. O cofre funciona offline e a consulta de logotipos é opcional. A senha mestra não tem recuperação remota. Guarde seu backup criptografado e a senha do arquivo separadamente.

[Segurança](SECURITY.md) · [Aviso de Privacidade](docs/PRIVACY.md) · [Termos de Uso](docs/TERMS.md) · [Contato de privacidade](docs/PRIVACY.md#direitos-e-contato) · [Backup e recuperação](docs/BACKUP-RECOVERY.md)

## Instalação

O APK release é destinado a aparelhos **ARM64** (`arm64-v8a`) com **Android 7.0 ou superior** (API 24). A biometria do cofre requer Android 11 ou superior e autenticação forte compatível.

1. Quando a release estiver disponível, baixe o APK ARM64 e confira o SHA-256 nas notas da versão.
2. Abra o APK pelo Android e autorize a instalação por essa origem se o sistema solicitar.
3. Para atualizar uma instalação da edição de distribuição que já usa o certificado definitivo do NevKey, instale sobre a versão atual para preservar os dados.

Instalações anteriores à rotação de assinatura devem seguir o [procedimento de assinatura e recuperação](docs/SIGNING.md).

## Projeto e créditos

Desenvolvido por [**Dark Neves**](https://github.com/DarkNeves) com Flutter e Dart. [Streak, por InlitX](https://github.com/InlitX/streak), é uma referência de apresentação, fluidez e personalização.

O código original está sob a [licença MIT](LICENSE). Fontes, ícones e marcas seguem seus [avisos e condições de terceiros](docs/THIRD-PARTY.md).

[Histórico de versões](CHANGELOG.md) · [Contribuir](CONTRIBUTING.md) · [Arquitetura](docs/ARCHITECTURE.md) · [Design system](docs/DESIGN_SYSTEM.md)

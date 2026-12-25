# Preparação da publicação no GitHub

## Repositório

- Endereço oficial `https://github.com/DarkNeves/NevKey`, remoto `origin`.
- Repositório privado. A autenticação local de DarkNeves confirmou acesso de escrita. Na consulta inicial, o repositório não anunciava branches ou tags e não tinha releases.
- Descrição sugerida — Cofre de senhas offline para Android, com armazenamento criptografado e aparência personalizável.
- Tópicos sugeridos — `android`, `flutter`, `dart`, `password-manager`, `offline-first`, `privacy`, `kotlin`.
- Imagem social — [1280 × 640](branding/social-preview.png). A configuração, a visibilidade, os refs e os assets remotos ficam para a etapa aprovada. [Prévia social no GitHub](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/customizing-your-repositorys-social-media-preview)
- A política de segurança indica o canal privado. Habilite e verifique esse canal antes da divulgação. O workflow local configura análise e testes e não incorpora credenciais de assinatura.

## Release

O build 19 foi compilado, assinado e instalado em atualização autorizada. A evidência disponível inclui os testes em emulador e a instalação concluída. A avaliação do One UI pelo proprietário segue sem confirmação registrada.

O build 20 inclui o endereço oficial. Use a tag local de versão prevista, as [notas](releases/1.1.2.md), o APK ARM64 assinado e seu arquivo SHA-256. O destino do botão é `https://github.com/DarkNeves/NevKey/releases/tag/v1.1.2`. O endereço já está preparado nos dois READMEs e ficará disponível com a publicação. A primeira release deve passar por rascunho no GitHub após a aprovação e a disponibilização do commit remoto. Preserve versões e bytes de artefatos já entregues. [Releases do GitHub](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository)

## Inspeção do material local

A revisão verificou os nomes e o conteúdo dos arquivos da preparação, os blobs Git alcançáveis por refs ou reflogs e as mensagens de commits e tags. Procurou bancos, backups, configurações privadas, chaves, keystores, credenciais em URLs e padrões de tokens. As ocorrências de senhas se referem a máscaras de exibição e dados fictícios de testes. A amostra de galeria passou por revisão visual e contém exclusivamente dados de demonstração. O APK release foi verificado com o certificado definitivo e passou pela inspeção de manifesto e arquivos incorporados.

O histórico contém um endereço de autor ou committer fora do domínio de anonimização do GitHub. Publique o histórico integral somente se o proprietário autorizar expor esse metadado. Conserve os commits locais e os pontos de restauração. [Privacidade de endereços de commit](https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address)

O inventário registra 998 serviços e 818 arquivos de marca com origem registrada. A origem registrada não documenta, por si só, autorização de redistribuição. Manrope e Lucide mantêm seus avisos empacotados. O SBOM tem 160 componentes e a revisão encontrou 47 dependências sem licença identificada, além de duas entradas que representam APIs da plataforma Android. As capturas que exibem marcas integram a revisão de publicação. [Avisos de terceiros](THIRD-PARTY.md)

## Atualizar a apresentação local

As imagens de `docs/branding` usam os PNGs oficiais de `src/Identidade` e a fonte Manrope. Os materiais em `docs/media` usam somente as capturas de `docs/screenshots` em molduras. O recorte circular e os detalhes internos do app nas capturas são os mesmos widgets da versão de demonstração.

Para repetir as capturas com o renderizador Flutter, defina `NEVKEY_PUBLICATION_EVIDENCE=1` e `NEVKEY_VISUAL_EVIDENCE` com um diretório de saída local e execute `flutter test test/visual_evidence_test.dart`. O teste monta o app com dados em memória e uma sessão fictícia.

## Revisão antes de publicar

- Resolva a autorização de redistribuição das marcas que permanecerem no código, no histórico público, no APK e nas capturas. Se uma permissão ficar pendente, a alternativa é usar símbolos genéricos e definir com o proprietário como preservar o histórico local e distribuir apenas material elegível.
- Complete os avisos e a cobertura de licenças das dependências no [inventário](SBOM.cdx.json).
- Submeta os [Termos de Uso](TERMS.md) e o [Aviso de Privacidade](PRIVACY.md) à revisão jurídica.
- Envie ao GitHub somente após a aprovação final do proprietário. Separe os arquivos públicos do material local de validação, das chaves privadas e de qualquer dado real.

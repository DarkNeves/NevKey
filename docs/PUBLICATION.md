# Preparação da primeira publicação do NevKey

O repositório oficial é [DarkNeves/NevKey](https://github.com/DarkNeves/NevKey). A cópia de distribuição usa a branch `main` e a tag `v1.1.3`. O remoto continua privado e o material desta etapa está preparado localmente.

## Distribuição

- A galeria em português e em inglês usa os widgets do build 21 renderizados com contas fictícias. Os READMEs direcionam à release `v1.1.3`, cujo endereço fica disponível na publicação.
- O rascunho reúne as [notas de versão](releases/1.1.3.md), o APK ARM64 assinado, o SHA-256 e o pacote de avisos de terceiros. Os APKs de versões privadas anteriores ficam no acervo local.
- Descrição sugerida — Cofre de senhas offline para Android, com armazenamento criptografado e aparência personalizável.
- Tópicos sugeridos — `android`, `flutter`, `dart`, `password-manager`, `offline-first`, `privacy`, `kotlin`.
- A imagem de compartilhamento em [1280 × 640](branding/social-preview.png) usa a logo oficial. O repositório inclui política de segurança, guia de contribuição, modelos de issues e análise e testes no GitHub Actions. O workflow não utiliza a chave do aplicativo. [Releases](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository)

## Histórico e revisão

A linha de distribuição foi sanitizada em clone separado. A mudança reescreveu os endereços de autoria e committer afetados para o endereço `noreply` da conta. A cópia também retirou recursos gráficos não liberados e capturas anteriores que os continham. Os commits e a cópia protegida de origem permanecem locais. A tag histórica `v1.1.2` identifica uma árvore sanitizada e não anuncia o APK privado anterior. [Privacidade de endereços de commit](https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address)

A revisão de licenças e as evidências técnicas estão no [SBOM](SBOM.cdx.json), nos [avisos de terceiros](THIRD-PARTY.md) e na [validação](VALIDATION.md). Os [Termos de Uso](TERMS.md) e o [Aviso de Privacidade](PRIVACY.md) continuam como propostas sujeitas à aprovação jurídica. A distribuição depende desse parecer e da autorização final do proprietário. [Subsídios jurídicos](LEGAL-REVIEW.md)

Após a aprovação, envie somente a linha sanitizada e os refs indicados. Confirme o destino do download e habilite o canal privado de segurança quando disponível. A manutenção acompanha estabilidade, segurança e compatibilidade.

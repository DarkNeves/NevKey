# NevKey

## Escopo e arquitetura

- Mantenha o app Android, offline e em português brasileiro.
- Organize mudanças por funcionalidade em `lib/features`. Mantenha composição e navegação em `lib/app`, componentes compartilhados em `lib/core/design_system` e integrações do Android em `lib/core/platform`.
- Concentre textos de interface no ARB e use as localizações geradas pelo Flutter. Mantenha nomes e comentários de código em inglês.
- Reutilize os tokens e componentes existentes. Verifique compactação, fontes ampliadas, rótulos semânticos, movimento reduzido e temas claro, escuro e AMOLED ao alterar a interface.
- Mantenha o código, os ativos e a identidade do NevKey independentes da referência Streak.

## Dados de desenvolvimento

- Use apenas contas e observações fictícias na versão de desenvolvimento. Use domínios reservados `.example` nas amostras.
- Persista credenciais somente por meio do repositório cifrado. SharedPreferences deve conter exclusivamente preferências. Faça a busca em memória e não acrescente cópias em claro ao armazenamento.
- Mantenha o cofre vazio no primeiro acesso. Restrinja contas fictícias ao ambiente de teste. Preserve migrações e dados existentes em toda falha de leitura ou gravação.
- Atualize `docs/SECURITY.md` ao introduzir operações que possam ler, escrever ou transmitir dados sensíveis.

## Validação e documentação

- Formate Dart com `dart format lib test`. Execute `flutter analyze` e `flutter test`.
- Valide mudanças de navegação, temas ou integrações nativas em dispositivo Android quando houver um disponível.
- Registre mudanças relevantes nos documentos correspondentes e no `CHANGELOG.md`. A raiz fica reservada à configuração e à orientação do projeto.

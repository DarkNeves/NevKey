# NevKey

## Escopo e arquitetura

- Mantenha o app Android, offline e em português brasileiro.
- Organize mudanças por funcionalidade em `lib/features`. Mantenha composição e navegação em `lib/app`, componentes compartilhados em `lib/core/design_system` e integrações do Android em `lib/core/platform`.
- Concentre textos de interface no ARB e use as localizações geradas pelo Flutter. Mantenha nomes e comentários de código em inglês.
- Reutilize os tokens e componentes existentes. Verifique compactação, fontes ampliadas, rótulos semânticos, movimento reduzido e temas claro, escuro e AMOLED ao alterar a interface.
- Mantenha o código, os ativos e a identidade do NevKey independentes da referência Streak.
- Use Lucide SVG empacotado, superfícies neutras para leitura, cápsula com área segura e avisos genéricos de topo. Reutilize `NevDialog`, `NevSelector` e `NevChoice`. Preserve os controles nativos de autenticação e seleção de arquivos.
- Centralize modais na área segura e compartilhe o progresso do cartão com o desfoque. Limite a composição a uma camada de desfoque de tela por pilha de diálogos.
- Use as superfícies de `Panel`, `NevField` e `NevAction`. Use texto puro nos títulos de Configurações e ícones nas opções. Preserve o indicador contínuo da cápsula e a ocultação imediata de conteúdo no bloqueio.
- Concentre os campos declarativos em `ServiceTemplates`. Mantenha o identificador da conta independente de senhas e mostre apenas campos preenchidos no detalhe. Preserve campos legados mesmo quando deixarem de aparecer no editor.

## Dados de desenvolvimento

- Use apenas contas e observações fictícias na versão de desenvolvimento. Use domínios reservados `.example` nas amostras.
- Persista credenciais somente por meio do repositório cifrado. SharedPreferences deve conter exclusivamente preferências. Faça a busca em memória e não acrescente cópias em claro ao armazenamento.
- Mantenha o cofre vazio no primeiro acesso. Restrinja contas fictícias ao ambiente de teste. Preserve migrações e dados existentes em toda falha de leitura ou gravação.
- Feche modais e limpe o estado de revelação ao bloquear. Verifique a versão do payload, a compatibilidade de backups e as permissões do manifesto quando esse fluxo mudar.
- Atualize `docs/SECURITY.md` ao introduzir operações que possam ler, escrever ou transmitir dados sensíveis.

## Validação e documentação

- Formate Dart com `dart format lib test`. Execute `flutter analyze` e `flutter test`.
- Valide mudanças de navegação, temas ou integrações nativas em dispositivo Android quando houver um disponível.
- Registre mudanças relevantes nos documentos correspondentes e no `CHANGELOG.md`. A raiz fica reservada à configuração e à orientação do projeto.

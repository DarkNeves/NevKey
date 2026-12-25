# NevKey

O NevKey está em manutenção desde a versão 1.0.0. Priorize correções de segurança, estabilidade e compatibilidade. Mantenha o escopo de funcionalidades enquanto vigorar esta fase.

## Escopo e arquitetura

- Mantenha o app Android e em português brasileiro. O cofre opera offline. A consulta opcional de logotipos é o único uso de rede autorizado.
- Organize mudanças por funcionalidade em `lib/features`. Mantenha composição e navegação em `lib/app`, componentes compartilhados em `lib/core/design_system` e integrações do Android em `lib/core/platform`.
- Concentre textos de interface no ARB e use as localizações geradas pelo Flutter. Mantenha nomes e comentários de código em inglês.
- Reutilize os tokens e componentes existentes. Verifique compactação, fontes ampliadas, rótulos semânticos, movimento reduzido e temas claro, escuro e AMOLED ao alterar a interface.
- Mantenha o código, os ativos e a identidade do NevKey independentes da referência Streak.
- Use Lucide SVG empacotado, superfícies neutras para leitura, cápsula com área segura e avisos genéricos de topo. Reutilize `NevDialog`, `NevSelector` e `NevChoice`. Preserve os controles nativos de autenticação e seleção de arquivos.
- Centralize confirmações na área segura com `NevConfirmation`. Abra seletores com `pickNevOption` em um painel inferior. Compartilhe o progresso da apresentação e do desfoque e mantenha somente uma camada de desfoque de tela ativa por pilha.
- Use as superfícies de `Panel`, `NevField` e `NevAction`. Use texto puro nos títulos de Configurações e ícones nas opções. Preserve o indicador contínuo da cápsula e a ocultação imediata de conteúdo no bloqueio.
- Concentre os campos declarativos em `ServiceTemplates`. Mantenha o identificador da conta independente de senhas e mostre apenas campos preenchidos no detalhe. Preserve campos legados mesmo quando deixarem de aparecer no editor.
- Use `NevFormSections` para o espaçamento externo contínuo dos formulários. Use `NevScrollBehavior` como fonte da inércia e dos limites elásticos. Preserve a identidade dos campos focados durante reconstruções e transfira a posição e a velocidade do gesto ao encerrar um painel inferior.
- A cápsula e a ação de adicionar compacta compartilham um recorte de fundo. Em carrosséis, mantenha credenciais completas com dimensões comuns em uma janela curta da sessão desbloqueada. Restrinja ações, foco e semântica ao cartão central assentado. Aplique a ocultação normal dos campos confidenciais às contas vizinhas e descarte as revelações ao iniciar o deslocamento. Use a superfície de credencial para o detalhe, com ações iconográficas semânticas e alvo de toque preservado. Retire conteúdos revelados no início do deslocamento e ao bloquear.
- Derive lista e carrossel da mesma organização filtrada nas Preferências. Organize por inicial, criação ou categoria sem alterar registros. Reuse a mesma física circular nos dois eixos. No eixo vertical, preserve a rolagem dos campos dentro da credencial. Use acento sólido com contraste nas ações e seleções e `NevScrollEdges` junto aos controles fixos. Pause o fundo do Cofre fora do destino ativo e em segundo plano.
- Mantenha cores e ícones individuais no payload cifrado e o tom ambiental nas preferências de aparência. Integre campos adicionais ao bloco principal de entradas. Valide logotipos empacotados e registre fontes e limites de redistribuição antes de adicionar marcas.

## Design system e revisão de interface

- Antes de criar, alterar ou revisar qualquer interface, consulte [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md), use obrigatoriamente as Skills `$apple-hig` e `$apple-design` e examine os componentes e fluxos equivalentes do NevKey. Registre as diretrizes que orientaram as decisões na revisão da mudança.
- Projete cada tela como parte de um fluxo. Compare hierarquia, densidade, estados, navegação e ações com as telas relacionadas. Mantenha a identidade visual das funcionalidades existentes ao introduzir novas funcionalidades.
- Use os tokens e componentes de `lib/core/design_system` em todas as telas. Evolua o componente compartilhado quando faltar uma variante recorrente. Concentre cores, espaçamentos, tipografia, tamanhos, bordas, elevação e movimento no tema ou no componente responsável pelo padrão. Evite estilos genéricos, improvisados ou inconsistentes e exceções locais sem finalidade documentada.
- Adapte ao Flutter os princípios de hierarquia, clareza, acessibilidade e movimento das referências da Apple. Mantenha as convenções do Android, os controles nativos, a identidade independente do NevKey, o azul de marca `#2C67C5` e as opções de personalização.
- Use a linguagem visual própria do NevKey em todos os controles, sem reproduzir aparência Material Design ou Material You. Use `NevPressable` para resposta discreta ao toque, foco visível e ativação por teclado. Evite ripple, splash, manchas de pressão e elevação transitória. Mantenha as dependências de infraestrutura e os diálogos nativos do Android para biometria e documentos.
- Aplique o checklist obrigatório do [design system](docs/DESIGN_SYSTEM.md#checklist-obrigatório-de-validação-visual) a toda mudança de interface. Registre as verificações realizadas e as que dependerem de um dispositivo. Use somente dados fictícios em testes e evidências.

## Dados de desenvolvimento

- Use apenas contas e observações fictícias na versão de desenvolvimento. Use domínios reservados `.example` nas amostras.
- Persista credenciais somente por meio do repositório cifrado. SharedPreferences deve conter exclusivamente preferências. Faça a busca em memória e não acrescente cópias em claro ao armazenamento.
- Considere nomes e valores de campos personalizados sensíveis. Mantenha ambos no payload cifrado, fora do índice de busca e da listagem do cofre. Crie campos como confidenciais por padrão e reaproveite a área de transferência sensível para a cópia explícita.
- Use identificação local por serviço, alias ou domínio. Mantenha sites informados, escolhas e imagens importadas no payload cifrado. A busca online começa desativada. Use apenas o adaptador HTTPS de logotipos já autorizado. Restrinja a consulta a domínios públicos confirmados ou do catálogo, mantenha a busca desativada por padrão e preserve as validações TLS, de destino e de conteúdo. Outros usos de rede requerem aprovação explícita.
- Mantenha o cofre vazio no primeiro acesso. Restrinja contas fictícias ao ambiente de teste. Preserve migrações e dados existentes em toda falha de leitura ou gravação.
- Feche modais e limpe o estado de revelação ao bloquear. Verifique a versão do payload, a compatibilidade de backups e as permissões do manifesto quando esse fluxo mudar.
- Atualize `docs/SECURITY.md` ao introduzir operações que possam ler, escrever ou transmitir dados sensíveis.

## Validação e documentação

- Formate Dart com `dart format lib test`. Execute `flutter analyze` e `flutter test`.
- Valide mudanças de navegação, temas ou integrações nativas em dispositivo Android quando houver um disponível.
- Registre mudanças relevantes nos documentos correspondentes e no `CHANGELOG.md`. A raiz fica reservada à configuração e à orientação do projeto.

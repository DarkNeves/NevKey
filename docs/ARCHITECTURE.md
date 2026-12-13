# Arquitetura

O NevKey executa localmente em Flutter/Dart e usa APIs Android para SQLite, Keystore, área de transferência e seleção de documentos. A composição vincula a navegação à sessão e aplica o design system compartilhado.

| Área | Responsabilidade |
| --- | --- |
| `lib/app` | Composição, observação do ciclo de vida e pilha de navegação vinculada à sessão. |
| `lib/core/security` | Derivação, cifragem, autenticação, sessão e orquestração de backup. |
| `lib/core/platform` | Contratos de armazenamento e dispositivo, canal Flutter e área de transferência. |
| `lib/core/design_system` | Tokens, superfícies, SVGs, seleção, diálogos e avisos. |
| `lib/features/vault` | Modelo, catálogo declarativo, codec, busca e operações de contas. |
| `lib/features/unlock` e `settings` | Configuração inicial, desbloqueio e preferências de segurança. |
| `android/app/src/main/kotlin/br/com/nevkey` | SQLiteOpenHelper, Android Keystore, autenticação biométrica e seletor nativo. |

## Composição da interface

O shell reúne Cofre, Gerador e Configurações. A cápsula calcula sua posição compartilhada de seleção de forma independente da transição da aba. O Cofre usa a mesma fonte de dados para busca, filtros e acesso rápido. Os registros apresentados como favoritos na faixa de acesso rápido ficam fora da listagem abaixo.

Os modais pertencem à pilha da sessão e compartilham o progresso entre superfície e fundo. A sobreposição no topo produz o único desfoque de tela e inclui as superfícies anteriores na amostra. Seletores usam um painel inferior com gesto no puxador. O componente de autenticação recebe o estado da sessão, o progresso da leitura e os controles de autenticação.

## Persistência e migrações

O leitor aceita o payload de contas v1, v2 e v3. O v2 adiciona os campos de acesso, o método e as opções de identificação ao registro cifrado. O v3 acrescenta uma lista de propriedades personalizadas ao registro. Ler uma conta antiga preserva os campos existentes e o instantâneo original. A gravação e o backup usam v3 quando o instantâneo contém campos personalizados e v2 nos demais casos. O esquema SQLite e as versões dos envelopes autenticados são independentes do payload.


`nevkey.db` fica no diretório privado de bancos de dados. A tabela `vault` guarda uma única linha com identificador constante, cabeçalho, conjunto cifrado das contas e envelope biométrico opcional. Todo o catálogo de contas, inclusive IDs, categorias, favoritos e datas, é serializado antes da cifra. O cabeçalho e o instantâneo inicial são gravados no mesmo INSERT. Atualizar o conteúdo, trocar o envelope da senha ou trocar o envelope biométrico são operações SQLite atômicas. Uma restauração válida substitui o instantâneo em uma instrução. Leituras grandes usam blocos dentro de uma transação para evitar os limites do CursorWindow.

O SQLite está no esquema 2. O leitor migra o esquema 1 adicionando a coluna opcional de biometria e deixa os BLOBs existentes intactos. Versões desconhecidas ou bases ilegíveis falham na abertura. A rotina de corrupção do SQLite é substituída para evitar exclusão automática. Há versões independentes para o conteúdo autenticado e o arquivo de backup.

O controller publica alterações após confirmação da gravação. A busca normaliza caixa e acentos e consulta serviço, nome, usuário, e-mail, categoria e identificador em memória. Senhas, anotações e PINs ficam fora do índice. O catálogo de serviços é local. Na Etapa 02, os dados de demonstração nunca foram persistidos, portanto o primeiro cofre real nasce vazio.

Ao bloquear, a chave e o controller são descartados e o MaterialApp monta uma pilha de navegação separada. Uma geração de sessão invalida resultados de operações criptográficas iniciadas antes do bloqueio. Uma gravação que já chegou ao SQLite pode completar a transação. Uma nova autenticação só prossegue depois que a operação em andamento termina.

# Arquitetura

O catálogo personalizado é armazenado no payload cifrado v7, com leitura dos formatos v1 a v6. A gravação de uma conta junto de um novo modelo passa pelo mesmo commit. Contas guardam sua própria imagem e modelo, além do vínculo com o serviço. O formato do SQLite permanece igual.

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

O shell reúne Cofre, Gerador e Configurações. A cápsula calcula sua posição compartilhada de seleção de forma independente da transição da aba. `groupVaultAccounts` ordena em memória por inicial, data de criação ou categoria. O carrossel circular usa a mesma sequência e alterna o eixo pelas Preferências. A pintura isolada do fundo pausa quando a aba, a rota ou o estado de primeiro plano mudam. Sua tonalidade é independente do acento nas ações.

Os modais pertencem à pilha da sessão e compartilham o progresso entre superfície e fundo. A sobreposição no topo produz o único desfoque de tela e inclui as superfícies anteriores na amostra. Seletores e o catálogo usam um painel inferior com gesto no puxador. A rota do editor mantém o painel montado abaixo dela. `NevScrollEdges` usa o alfa do conteúdo para mostrar o fundo real antes do recorte. O carrossel usa `Flow` para transladar e escalonar a pintura das credenciais sobre layouts de dimensões fixas. A entrada compartilha o relógio da rota com o desfoque, e a trilha de saída preserva os valores anteriores. A sobreposição muda quando os cartões centrais se encontram lado a lado. No eixo vertical, o gesto navega pelo carrossel e os controles acessíveis continuam disponíveis para conteúdo longo.

## Persistência e migrações

O leitor aceita os payloads de contas v1 a v7. O v2 adiciona os campos de acesso, o método e as opções de identificação ao registro cifrado. O v3 acrescenta propriedades personalizadas. O v4 acrescenta o domínio público informado, a preferência de logotipo e uma tabela de imagens compartilhada. O v5 acrescenta cor sólida ou degradê e ID Lucide opcionais por conta. O v6 acrescenta tintas independentes, uma lista ordenada de categorias e referências de contas. O v7 acrescenta serviços personalizados, modelos e vínculos. O controlador grava categorias, serviços e contas juntos. Isso mantém exclusão e transferência atômicas, inclusive se o armazenamento falhar. Cada gravação usa a menor versão capaz de representar seus dados e inclui apenas imagens referenciadas. O esquema SQLite e as versões dos envelopes autenticados são independentes do payload.


`nevkey.db` fica no diretório privado de bancos de dados. A tabela `vault` guarda uma única linha com identificador constante, cabeçalho, conjunto cifrado das contas e envelope biométrico opcional. Todo o catálogo de contas, inclusive IDs, categorias, favoritos e datas, é serializado antes da cifra. O cabeçalho e o instantâneo inicial são gravados no mesmo INSERT. Atualizar o conteúdo, trocar o envelope da senha ou trocar o envelope biométrico são operações SQLite atômicas. Uma restauração válida substitui o instantâneo em uma instrução. Leituras grandes usam blocos dentro de uma transação para evitar os limites do CursorWindow.

O SQLite está no esquema 2. O leitor migra o esquema 1 adicionando a coluna opcional de biometria e deixa os BLOBs existentes intactos. Versões desconhecidas ou bases ilegíveis falham na abertura. A rotina de corrupção do SQLite é substituída para evitar exclusão automática. Há versões independentes para o conteúdo autenticado e o arquivo de backup.

O controller publica alterações após confirmação da gravação. A busca normaliza caixa e acentos e consulta serviço, nome, usuário, e-mail, categoria e identificador em memória. Senhas, anotações e PINs ficam fora do índice. O catálogo de serviços é local. Na Etapa 02, os dados de demonstração nunca foram persistidos, portanto o primeiro cofre real nasce vazio.

Ao bloquear, a chave e o controller são descartados e o MaterialApp monta uma pilha de navegação separada. Uma geração de sessão invalida resultados de operações criptográficas iniciadas antes do bloqueio. Uma gravação que já chegou ao SQLite pode completar a transação. Uma nova autenticação só prossegue depois que a operação em andamento termina.

## Identificação visual de serviços

`ServiceCatalog` resolve identificadores explícitos, nomes, aliases e domínios por igualdade e sufixo DNS delimitado. A expansão usa metadados declarativos separados e índice de texto em memória. Sinais conflitantes mantêm disponível o símbolo da categoria. `ServiceBadge` apresenta a imagem particular guardada no cofre, o ícone Lucide escolhido ou o símbolo de serviço e categoria do catálogo. A pesquisa e a resolução dos IDs rodam offline. [Distribuição dos símbolos](BRAND-DISTRIBUTION.md)

O editor oferece associação automática, escolha de marca do catálogo, imagem da galeria e ícone genérico. O seletor Android devolve apenas PNG de tamanho controlado ao editor da sessão atual. Uma ação explícita confirma o uso da imagem antes da gravação. O payload v4 cifra as associações e deduplica imagens de bytes iguais em cada instantâneo e backup. Imagens deixadas sem referência saem da próxima gravação. O reaproveitamento automático de resultados de descoberta é restrito ao mesmo domínio público.

As cores da credencial vêm do catálogo ou de uma amostra reduzida dos pixels de imagens já presentes na sessão. O carrossel monta até cinco credenciais completas na rota, aplica resultados de paleta estáveis durante o gesto e descarta suas referências ao fechar. Apenas o cartão central assentado recebe interação e semântica. A ausência de uma amostra confiável segue para a marca conhecida ou o acento do aplicativo.

### Consulta externa opcional

Para a infraestrutura de consulta, a fonte escolhida é o próprio site identificado, por HTTPS, a partir de caminhos comuns de favicon e ícone de toque. Isso evita conta, chave e custo de intermediário. A disponibilidade e a qualidade variam por site, e a marca continua sujeita às condições do titular. O editor aplica o resultado validado ao rascunho da conta. O salvamento confirma a associação, e a pessoa pode substituir a imagem depois. A configuração se chama **Buscar logotipos online**. O adaptador de produção usa Dart e o contrato de transporte permite testes com respostas simuladas.

| Fonte avaliada | Decisão |
| --- | --- |
| [HTML Living Standard](https://html.spec.whatwg.org/multipage/links.html#rel-icon) e ícones dos próprios sites | Origem direta, sem chave e com resolução variável. Consulta caminhos comuns e, quando necessário, links de ícone e manifesto da mesma origem com limites de tamanho e quantidade. |
| [Google Favicons](https://developers.google.com/search/docs/appearance/favicon-in-search) | A documentação do Google descreve favicons na busca. O endpoint público usado como CDN por terceiros carece de contrato oficial de API, e enviaria o domínio a um intermediário. |
| [Logo.dev](https://www.logo.dev/pricing) | Tem cobertura de marcas e limites documentados. A camada gratuita exige chave publicável e atribuição, com oferta de planos pagos. |
| [Brandfetch](https://docs.brandfetch.com/logo-api/overview) | Tem CDN e disponibilidade documentados. Exige cadastro e identificador público com regras de uso e limites. |

A Etapa 08 adiciona `INTERNET` para a consulta de logotipos. A busca começa desativada. O adaptador conecta ao endereço público validado, estabelece TLS para o nome aprovado e rejeita redirecionamentos para outra origem. Alterar o serviço, desativar a opção ou sair do editor cancela a solicitação. Marcas empacotadas são resolvidas localmente. Para um serviço ambíguo, o editor pede o domínio público.

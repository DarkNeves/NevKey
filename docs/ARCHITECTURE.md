# Arquitetura

NevKey usa Flutter e Dart com um único aplicativo Android. O código é organizado por funcionalidade. O ponto de composição é `lib/main.dart`, que inicializa as preferências e injeta o adaptador de feedback tátil.

| Área | Responsabilidade atual |
| --- | --- |
| `lib/app` | Composição do MaterialApp, temas e shell navegável. |
| `lib/core/design_system` | Temas, tokens, componentes e layout das páginas. |
| `lib/core/security` | Delimitação do que a versão de desenvolvimento aceita armazenar. |
| `lib/core/platform` | Interface de feedback e implementação via Flutter. |
| `lib/features/vault` | Dados fictícios constantes, filtragem e apresentação. |
| `lib/features/generator` | Composição de amostras e controles em memória. |
| `lib/features/settings` | Tela e controller de preferências locais. |
| `lib/features/unlock` e `lib/features/backup` | Prévia informativa dos módulos planejados. |
| `lib/l10n` | Textos em português brasileiro e saída gerada pelo Flutter. |

O shell mantém o estado das três páginas em uma pilha indexada. Em larguras a partir de 720 dp, apresenta navegação lateral. A partir de 1060 dp, a barra lateral fica expandida. Os detalhes fictícios são exibidos por painel modal. O botão Voltar retorna ao Cofre se outra seção estiver ativa.

`AppearancePreferences` mantém apenas tema, estilo, cor e feedback em SharedPreferences. Preferências usam identificadores estáveis. As amostras do Cofre são constantes e as do Gerador vivem na tela. Nenhuma tela aceita uma credencial para cadastro.

Quando o cofre funcional for implementado, o domínio terá entidades e contratos de repositório em Dart, com a persistência criptografada em um adaptador de dados. A sessão será responsável por acesso às rotas privadas e pelo ciclo de vida da chave. O design system seguirá independente dessas operações.

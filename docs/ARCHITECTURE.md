# Arquitetura

NevKey usa Flutter e Dart com um único aplicativo Android. `lib/main.dart` inicializa as preferências e injeta o adaptador de feedback tátil. O shell cria uma instância de `DemoVaultController` por sessão.

| Área | Responsabilidade |
| --- | --- |
| `lib/app` | Composição do MaterialApp, rotas de seção e navegação adaptativa. |
| `lib/core/design_system` | Temas, tokens, superfícies, componentes e transições. |
| `lib/core/security` | Limites de armazenamento da versão de desenvolvimento. |
| `lib/core/platform` | Feedback tátil e ponte com a área de transferência do Android. |
| `lib/features/vault` | Modelo, controller em memória, catálogo local, consulta e cadastro de contas. |
| `lib/features/generator` | Gerador complementar de amostras em memória. |
| `lib/features/settings` | Preferências locais de aparência e interação. |
| `lib/features/unlock` e `lib/features/backup` | Prévia informativa dos módulos planejados. |
| `lib/l10n` | Textos em português brasileiro e recursos gerados pelo Flutter. |

## Navegação e contas

O Cofre abre como primeira seção no ambiente demonstrativo. A pilha de seções preserva a busca e os filtros ao alternar para Gerador ou Configurações. A navegação compacta é flutuante. A partir de 720 dp, o shell usa navegação lateral, expandida a partir de 1060 dp. O botão Voltar retorna ao Cofre quando outra seção está ativa.

O fluxo de cadastro abre o catálogo local e, em seguida, um formulário preenchido com o serviço selecionado ou com o nome personalizado. O formulário devolve apenas os dados validados à seção do Cofre. O controller atribui identificadores por conta, mantém a data de criação durante a edição e atualiza a lista e os detalhes. Várias contas podem compartilhar o mesmo serviço.

A busca usa termos sem distinção de caixa e acentos e inclui serviço, conta, usuário, e-mail e categoria. A senha fica fora da busca e da lista. No detalhe, cada operação de cópia é explícita. As contas são mantidas em memória e as preferências de aparência continuam no SharedPreferences.

O próximo incremento substituirá o controller demonstrativo por uma sessão com acesso às rotas privadas e um repositório criptografado. O modelo e os formulários definem os dados que o futuro adaptador deve preservar.

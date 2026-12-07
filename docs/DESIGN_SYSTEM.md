# Design system

## Identidade visual

O azul `#2C67C5` é a referência. Manrope e os SVGs Lucide 0.468.0 são empacotados. A infraestrutura Material 3 fornece semântica, foco e controles nativos, enquanto a aparência usa os componentes do NevKey. [Lucide](https://github.com/lucide-icons/lucide/tree/0.468.0)

As bases são `#F1F6FF` em Claro, `#071123` em Escuro e `#000000` em AMOLED. Sistema acompanha o Android. A cor escolhida aparece nos controles ativos, no halo ambiente e nas pequenas áreas de destaque. Use a mesma superfície neutra nos cartões de contas e mantenha o serviço e o identificador como a hierarquia principal.

`Panel` usa contorno fino e uma iluminação diagonal localizada. Reserve elevação para superfícies que flutuam sobre o conteúdo. `ServiceBadge` usa uma placa com leve tom da categoria, símbolo Lucide e contraste que acompanha o tema. `NevField` usa o mesmo tratamento em pesquisa e senha. `NevAction` aplica estados neutro, ativo e destrutivo com cor no texto, no ícone e na superfície.

## Navegação e modais

A cápsula compacta tem largura máxima de 352 dp, três destinos com mesma largura e um único indicador de tamanho constante. A posição é interpolada a partir do ponto atual ao trocar de destino. Ícones e rótulos derivam a ênfase dessa mesma posição. Em larguras a partir de 720 dp, os destinos ficam no trilho lateral. O Streak Classic foi consultado para proporções, posição compartilhada, movimento e vidro. A implementação do NevKey usa as próprias curvas e geometria. [Streak Classic](https://github.com/InlitX/streak/blob/ad97ef8/lib/app/classic_nav_bar.dart) · [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/tab-bars)

O Cofre concentra pesquisa, filtros e contas. Até dois favoritos ocupam a faixa Acesso rápido e ficam fora da listagem abaixo. Enquanto há uma busca, o cabeçalho e a faixa cedem espaço aos resultados. Categorias filtram o conteúdo e o FAB fica acima da cápsula, com espaço reservado na lista e visibilidade ajustada ao teclado.

Use `NevDialog` nos seletores, nos detalhes e nas confirmações. Centralize na área segura disponível e permita rolagem no conteúdo. O fundo e o cartão recebem o mesmo progresso desde a primeira atualização da transição. O fundo tem uma camada de desfoque recortada com sigma moderado. Opacidade, escala e deslocamento afetam o cartão. Uma confirmação aberta sobre outro modal reaproveita o fundo já desfocado. As notificações usam uma superfície elevada sem desfoque adicional. [Flutter BackdropFilter](https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html)

As três ações do detalhe usam `NevActionStrip` com largura e altura compartilhadas. Destaque Excluir de forma discreta e preserve a confirmação. Ao favoritar, aplique seleção à superfície inteira. Use SVG ChevronLeft e rótulo acessível nas páginas internas.

## Desbloqueio e primeiro acesso

A abertura combina uma composição vetorial local e uma superfície sobreposta para autenticação. O painel muda de altura com o espaço disponível e o formulário rola com o teclado aberto. Mantenha a senha oculta ao entrar e depois de perder o foco. A visibilidade depende de ação explícita. Os avisos de recuperação, os erros, as tentativas e o diálogo Android de biometria fazem parte do fluxo.

A apresentação acompanha a leitura do cofre e a conclusão da autenticação. O conteúdo protegido entra apenas depois da sessão aberta.

## Preferências, temas e movimento

| Estilo | Raio dos painéis | Espaçamento base | Sigma aproximado da cápsula | Movimento |
| --- | --- | --- | --- | --- |
| Classic | 24 dp | 16 dp | 9 | 225 ms, desaceleração cúbica |
| Minimal | 15 dp | 13 dp | 7 | 160 ms, desaceleração simples |
| Express | 32 dp | 19 dp | 11 | 275 ms, desaceleração quártica |

Nas Configurações, use títulos de seção em texto, ícones nas opções, divisórias internas e escolhas compactas no próprio grupo. A paleta tem 14 cores e um ajuste personalizado. O seletor continua oferecendo prévia, confirmação e retorno ao azul de marca.

Prefira alvos de toque de 48 dp, status de seleção semântico, texto capaz de quebrar linha e feedback tátil opcional. As transições respeitam `MediaQuery.disableAnimationsOf`. Erros dos avisos de topo podem ser dispensados depois da leitura. Preserve os diálogos Android de autenticação e seleção de arquivos.

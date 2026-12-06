# Design system

## Cor, tipografia e superfícies

A cor de marca é `#2C67C5`. O Material 3 deriva a paleta do destaque escolhido. As bases são `#F1F6FF` em Claro, `#071123` em Escuro e `#000000` em AMOLED. Sistema segue o Android. O halo radial, o gradiente do Cofre e as superfícies translúcidas usam o destaque. Os painéis de conta usam a mesma base neutra dentro de cada tema. A cor do serviço fica no ícone e o texto preserva a identificação.

Manrope é empacotada localmente. `NevIcon` aplica a cor do tema a SVGs Lucide de traço arredondado, com grade de 24 e espessura de 2. A versão do ativo é 0.468.0, e a licença acompanha os SVGs. O catálogo usa símbolos de categorias e serviços sem logotipos. [Lucide 0.468.0](https://github.com/lucide-icons/lucide/tree/0.468.0)

Foram avaliados Phosphor (vários pesos), Tabler (traços geométricos) e Iconoir (traço leve). Lucide preserva a consistência com o NevKey e cobre as ações sem misturar famílias. [Phosphor](https://phosphoricons.com/) · [Tabler](https://tabler.io/icons) · [Iconoir](https://iconoir.com/)

## Estilos e preferências

| Estilo | Raio dos painéis | Espaçamento base | Sigma do vidro | Movimento |
| --- | --- | --- | --- | --- |
| Classic | 24 dp | 16 dp | 17 | 225 ms, desaceleração cúbica |
| Minimal | 15 dp | 13 dp | 14 | 160 ms, desaceleração simples |
| Express | 32 dp | 19 dp | 21 | 275 ms, desaceleração quártica |

A paleta oferece 14 cores e uma opção personalizada por matiz, saturação, luminosidade e hexadecimal. A prévia usa o tema e o estilo selecionados. Cancelar descarta as mudanças. Restaurar o azul seleciona `#2C67C5` e Aplicar confirma. O destaque de botões ganha uma variante adequada ao contraste com o texto do tema.

## Navegação, interação e acessibilidade

Em telas compactas, Cofre, Gerador e Configurações ficam em uma cápsula de vidro com indicador deslizante. A navegação lateral assume os mesmos destinos a partir de 720 dp. O Cofre abre diretamente na busca, preserva seu próprio título, e concentra a criação no FAB acima da cápsula. Reserve espaço na rolagem para alcançar os últimos registros. A busca, os três filtros e os cartões compartilham o alinhamento lateral. O teclado libera a área da cápsula e do FAB.

Use `GlassSurface` com desfoque recortado para cápsula e avisos, `Panel` para leitura, `NevChoice` para seleção e `NevSelector` para abrir seletores. `NevDialog` adapta largura, área segura, teclado e rolagem. O detalhe usa o formato flutuante. O botão de voltar das páginas internas usa ChevronLeft com o rótulo de acessibilidade do Android. Mantenha o diálogo biométrico e o seletor de arquivos nativos.

A cápsula e as camadas flutuantes foram estudadas no modo Classic do Streak e nas orientações de navegação do iOS. A identidade, a composição e os componentes são do NevKey. [Streak](https://github.com/InlitX/streak) · [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/tab-bars)

`NevNoticeHost` exibe um aviso por vez, na área segura superior, com ícone e mensagem genérica. Sucessos, alertas e informações são transitórios. Erros podem ser dispensados após leitura. Use rótulos semânticos nos controles, região viva nos avisos e seleções que continuem distinguíveis com cores personalizadas.

Use os tokens de movimento em trocas de aba, navegação, cartões, avisos e entrada. `MediaQuery.disableAnimationsOf` simplifica as transições e deixa a inicialização estática. Mantenha o tempo dos movimentos entre 150 e 300 ms nas condições normais. A tela de abertura acompanha a leitura do cofre e a entrada na sessão, sem atraso artificial.

# Design system

## Cor, tipografia e superfícies

A cor de marca é `#2C67C5`. O Material 3 deriva seu esquema do destaque escolhido. Superfícies claras têm base `#F1F6FF`, as escuras usam `#071123` e o tema AMOLED parte de `#000000`. O halo radial próximo ao cabeçalho e os tons dos contornos dão profundidade sem comprometer a leitura. O tema Sistema segue o brilho do Android. Manrope e Lucide são empacotadas localmente.

O Cofre concentra busca, filtros e a ação Adicionar conta na primeira área visível. Seu cabeçalho usa gradiente azul, um desenho geométrico local e hierarquia tipográfica curta. Os símbolos de serviço se distinguem por forma e cor. Todos têm os nomes correspondentes escritos em texto. O Streak orientou a hierarquia e a composição de superfícies. As formas, cores e o código do NevKey foram criados para o projeto.

## Estilos

| Estilo | Cartões | Espaçamento base | Desfoque | Movimento próprio |
| --- | --- | --- | --- | --- |
| Classic | Raio de 24 dp e camadas suaves | 16 dp | 20 | 250 ms, desaceleração cúbica |
| Minimal | Raio de 15 dp e acabamento discreto | 13 dp | 14 | 160 ms, desaceleração simples |
| Express | Raio de 32 dp e contraste mais intenso | 19 dp | 28 | 355 ms, desaceleração quártica |

Os estilos compartilham fluxo e conteúdo. A configuração oferece azul NevKey, verde-petróleo e violeta.

## Navegação, movimento e acessibilidade

Use `GlassSurface` para a barra flutuante e a navegação lateral. O desfoque do conteúdo ao fundo é restringido aos limites arredondados do componente. A barra compacta fica afastada das bordas e o conteúdo tem espaço para passar por baixo e continuar alcançável na rolagem. O indicador ativo desliza entre os destinos. As telas de catálogo, formulário e detalhe usam transição curta de opacidade e deslocamento.

Use `Panel` para superfícies de leitura ou interação, `ServiceBadge` para símbolos locais e `ScreenHeading` e `SectionTitle` para títulos. Controles de ícone recebem rótulos semânticos e estados selecionados têm contraste. Textos e opções podem quebrar linha com fonte ampliada. As transições próprias consultam `MediaQuery.disableAnimationsOf` e o feedback tátil é opcional.

A Etapa 03 reutiliza superfícies, tipografia e transições nas telas de desbloqueio, segurança e backup. Os próximos ajustes de navegação e cartões ficam no roadmap.

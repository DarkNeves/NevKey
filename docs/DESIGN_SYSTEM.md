# Design system

## Cor e tipografia

A cor de marca e destaque inicial é `#2C67C5`. Os esquemas Material 3 são gerados a partir do destaque. As variantes escuras usam uma tonalidade mais clara para ícones e ações. Os fundos padrões são `#F5F7FB` no claro, `#101722` no escuro e `#000000` no AMOLED. Os cartões têm superfície própria em cada tema. A opção Sistema segue o brilho do Android.

Manrope é a fonte de interface e está embutida no APK com sua licença OFL. A amostra do gerador usa a fonte monoespaçada local. Ícones vêm do Lucide. A ilustração circular do Cofre e o ícone do Android foram desenhados para o NevKey.

## Estilos

| Estilo | Cartões | Espaçamento base | Movimento próprio |
| --- | --- | --- | --- |
| Classic | Raio de 24 dp e superfícies suaves | 16 dp | 220 ms, desaceleração cúbica |
| Minimal | Raio de 13 dp e contornos finos | 12 dp | 160 ms, desaceleração simples |
| Express | Raio de 32 dp, superfícies mais coloridas e título maior | 20 dp | 320 ms, desaceleração quártica |

Os estilos compartilham conteúdo e padrões de interação. A configuração de cor oferece azul NevKey, verde-petróleo e violeta.

## Componentes e acessibilidade

Use `Panel` para superfícies e ações em cartões, `IconTile` para ícones de contexto e `ScreenHeading` e `SectionTitle` para títulos. Use controles Material 3 com estado selecionado e semântica nativa. Dê rótulos aos controles somente de ícone. Marque elementos decorativos como excluídos da semântica. Deixe os textos e as opções quebrarem linha com fonte ampliada.

As transições próprias consultam `MediaQuery.disableAnimationsOf`. O feedback tátil é opcional. Em telas compactas, o shell usa navegação inferior. Em telas amplas, a navegação é lateral e o conteúdo principal tem largura máxima de 760 dp.

As capturas do Streak serviram como referência de hierarquia, cartões e continuidade visual. Confira a interface do NevKey nos três temas, nos estilos disponíveis e com fontes ampliadas ao mudar os tokens.

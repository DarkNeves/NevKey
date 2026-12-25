# Design system do NevKey

Este documento é a referência visual oficial do NevKey para Flutter no Android. Antes de criar, alterar ou revisar uma interface, consulte `$apple-hig` e `$apple-design`, compare a mudança com as telas vizinhas e aplique o checklist deste documento. A auditoria registra a linha de base da Etapa 05. Os padrões orientam a implementação e a evolução do redesign aprovado.

## Identidade e decisões de produto

- Dê prioridade a ler, localizar e operar com confiança. Mantenha superfícies calmas, texto em primeiro plano, poucos acentos e uma ação principal por contexto.
- Use `#2C67C5` como azul de marca e opção padrão. Preserve a personalização de aparência e o reconhecimento do NevKey em todas as combinações de tema e estilo.
- Use Manrope e Lucide SVG empacotados, com espaçamento, cápsula e composição próprios. Considere o Streak Classic uma referência de qualidade para proporção e continuidade da navegação. Preserve a autoria da identidade, dos ativos, do código e das interações do NevKey. [Referência Streak Classic](https://github.com/InlitX/streak/blob/ad97ef8/lib/app/classic_nav_bar.dart)
- Adapte os princípios da Apple de hierarquia, familiaridade, feedback e fluidez às convenções do Android. A interface do NevKey usa a própria linguagem visual inspirada no iOS. Material permanece como infraestrutura Flutter, com splash e sombras transitórias suprimidos. Use os controles nativos Android de biometria e documentos. Use TalkBack, escala de texto, Voltar, insets e teclado do Android como critérios de aceitação.
- Dê a cada elemento uma função de leitura, navegação, ação ou feedback. Use tipografia, alinhamento e espaço para construir hierarquia. Elimine texto redundante, decoração avulsa, empilhamento de superfícies, gradientes gratuitos e efeitos que competem com a tarefa.

## Arquitetura de tokens e componentes

| Camada | Responsabilidade |
| --- | --- |
| Fundação em `lib/core/design_system` | Resolva a aparência em `NevKeyTheme`. Use `ColorScheme` e `TextTheme` para papéis semânticos e `NevKeyTokens` para os papéis próprios de espaçamento, raios, superfície, profundidade e movimento. |
| Componentes em `lib/core/design_system` | Encapsule geometria, estilos, semântica e estados. Use variantes nomeadas pela finalidade, como ação principal, secundária e destrutiva. |
| Composição em `lib/app` | Mantenha destinos, restrições da janela, sessão, posicionamento da cápsula e trilho lateral no shell. Use a fundação compartilhada para aparência e movimento. |
| Funcionalidades em `lib/features` | Componha fluxos, dados e ações com os componentes existentes. Mantenha o catálogo, o significado dos campos e o mapeamento das categorias no Cofre. Localize os textos no ARB. |
| Android em `lib/core/platform` | Use os adaptadores existentes para feedback, autenticação, seleção de arquivos e área de transferência. Preserve os contratos nativos. |

Prefira `context.palette`, `context.type`, `context.tokens` e `context.motion` aos estilos manuais. Um valor recorrente pertence ao tema quando vale para vários componentes e ao componente quando define apenas sua geometria. Reserve aritmética local para dimensões que dependam da janela, dos insets ou do conteúdo. Ao introduzir uma exceção, documente a finalidade e mostre como a solução funciona nas telas relacionadas. Adicione um componente compartilhado quando houver um padrão de uso concreto.

`NevKeyTheme` recebe o contrato visual de `appearance.dart` no design system. `AppearancePreferences` lê e grava as preferências em Configurações. Os nomes, valores e chaves existentes seguem o contrato anterior.

## Paleta, materiais e temas

| Aparência | Fundo de leitura | Base dos painéis | Aplicação |
| --- | --- | --- | --- |
| Claro | `#F5F8FF` | `#FFFFFF` | Texto escuro, painéis neutros e contorno discreto. |
| Escuro | `#080C14` | `#111C30` | Texto claro e separação por superfície ou contorno. |
| AMOLED | `#000000` | `#10151E` | Fundo preto, com painéis distinguíveis e halos contidos. |
| Sistema | Segue o Android | Segue a aparência resolvida | Acompanha a preferência do sistema em tempo de execução. |

A tabela registra as cores-base atuais. O tema resolve as variações finais de painel, primeiro plano e borda. A paleta oferece 41 cores predefinidas em oito famílias. Preserve a entrada de cor hexadecimal, a prévia antes de aplicar e o retorno ao azul de marca. Calcule a cor de ação e seu primeiro plano como um par de contraste. Verifique também texto, foco, ícones, indicadores e estados sobre suas superfícies efetivas, inclusive depois de misturar as cores translúcidas. Preserve os papéis de erro, aviso e sucesso com qualquer acento. Identifique seleção e status também por rótulo, ícone ou forma.

- Use fundo, listas, cartões, campos e conteúdo de diálogos com superfícies neutras e legíveis. Restrinja os tons de categoria a placas de ícones ou marcadores discretos. Um gradiente só se justifica quando reforça a marca na abertura ou melhora a separação de uma camada funcional.
- Reserve a sombra curta e suave para superfícies suspensas. Em cartões de leitura, use o contorno fino e a diferença tonal. Use o mesmo material para superfícies com a mesma função.
- Reserve a translucidez de navegação à cápsula e à ação circular de cadastro. As duas formas compartilham um filtro de fundo, com preenchimentos próprios e alternativa opaca em alto contraste e quando houver uma rota superior. O trilho prioriza uma superfície estável. No modal, use um cartão legível e apenas uma camada de desfoque de tela por pilha. Avisos de topo usam superfície elevada sem desfoque adicional.
- Use um único efeito de separação por borda sobreposta quando houver conteúdo rolando atrás da navegação. Preserve a legibilidade com e sem o efeito e evite sobrepor vidro a vidro. [HIG › Materials](https://developer.apple.com/design/human-interface-guidelines/materials) · [HIG › Color](https://developer.apple.com/design/human-interface-guidelines/color)

### Identidade oficial 1.1

| Token em `NevBrand` | Cor | Papel |
| --- | --- | --- |
| `blue` | `#2C67C5` | Marca e acento padrão |
| `deepBlue` | `#163A81` | Profundidade institucional |
| `brightBlue` | `#5189E8` | Iluminação institucional |
| `nightBlue` | `#111C30` | Painéis escuros e base da abertura |
| `polarWhite` | `#F5F8FF` | Fundo claro e texto sobre a abertura |
| `premiumBlack` | `#080C14` | Fundo escuro |
| `white` | `#FFFFFF` | Painéis claros e contraste |
| `blueGray` | `#DCE4F2` | Base das bordas claras |

O degradê oficial segue `#163A81 → #2C67C5 → #5189E8`. Use-o em Sobre o NevKey e na abertura. O fundo ambiental do Cofre conserva a cor escolhida e sua animação. Acompanhe o esquema de contraste resolvido para texto, controles e estados.

`NevBrandMark` usa a arte original sem deformação. Na abertura, três recortes do monograma convergem e recebem um reflexo curto até a arte final. Use `NevMotion.brandEntrance` com duração de 420 ms. A saída para o conteúdo acompanha o estado de inicialização e autenticação. A composição da abertura e do desbloqueio compartilha o símbolo, sem criar uma etapa de espera. Em movimento reduzido, use a versão estática no Flutter. No Android, use a arte estática no splash nativo.

Use `NevSelector` e `pickNevOption` para o ícone. Mostre a imagem real de cada opção, o nome e a seleção semântica. O launcher pode mascarar a arte adaptativa e controla a atualização de atalhos fixados. [Apple HIG · App icons](https://developer.apple.com/design/human-interface-guidelines/app-icons) · [Apple HIG · Motion](https://developer.apple.com/design/human-interface-guidelines/motion) · [Apple · Designing Fluid Interfaces](https://developer.apple.com/videos/play/wwdc2018/803/)

## Tipografia, espaço e geometria

A hierarquia usa Manrope pelo `TextTheme`. A tabela registra os papéis da escala. Use tamanhos lógicos de texto do Flutter, que respeitam a escala do Android. `NevSpace`, `NevSize` e `NevMotion` concentram dimensões fixas e tempos de transição, enquanto `NevKeyTokens` resolve as variações de tema e estilo.

| Papel | Token Flutter | Tamanho / peso de referência |
| --- | --- | --- |
| Título de destino | `headlineLarge` | 36 / 800, com 40 no Express |
| Título de página interna, modal ou grupo destacado | `titleLarge` ou `titleMedium` | 22 / 800 ou 16 / 800 |
| Texto de leitura e instruções | `bodyLarge` ou `bodyMedium` | 16 ou 14 / 400 |
| Rótulo de ação | `labelLarge` | 14 / 800 |
| Metadados e apoio | `bodySmall` ou `labelMedium` | 12 / 400–600 |

- Use tracking mais fechado nos títulos grandes e próximo do padrão no corpo. Dê entrelinha suficiente para instruções e erros em várias linhas. Mantenha títulos de seção das Configurações em texto puro. Use caixa de frase e verbos claros nas ações em português brasileiro.
- Consolide os intervalos recorrentes de 4, 8, 12, 16, 20, 24 e 32 dp para relações de proximidade, controles, grupos, margens e seções. Os estilos podem variar a densidade por tokens. Alinhe bordas de campos, cartões, títulos e listas à mesma margem da área de conteúdo. Preserve alinhamentos direcionais e insets do sistema.
- Use o raio do tema nos painéis e um raio proporcional menor nos controles internos. Use contorno de 1 dp como base e foco com contorno contrastante, normalmente de 2 dp. Mantenha raios concêntricos em elementos aninhados e reserve o formato de cápsula à navegação e a controles que expressem seleção compacta.
- Escalone títulos, rótulos, ícones relevantes e layout juntos. Empilhe colunas quando o texto ampliado precisar de espaço. Garanta acesso ao identificador completo e às ações mesmo quando uma apresentação compacta exigir abreviação visual. [HIG › Typography](https://developer.apple.com/design/human-interface-guidelines/typography) · [HIG › Layout](https://developer.apple.com/design/human-interface-guidelines/layout)

| Estilo atual | Raio dos painéis | Espaçamento base | Sigma aproximado da cápsula | Transição base |
| --- | --- | --- | --- | --- |
| Classic | 24 dp | 16 dp | 9 | 225 ms, `easeOutCubic` |
| Minimal | 15 dp | 13 dp | 7 | 160 ms, `easeOut` |
| Express | 32 dp | 19 dp | 11 | 275 ms, `easeOutQuart` |

Preserve os três estilos como variações da mesma linguagem. As escolhas visuais de cada estilo mantêm a mesma ordem de leitura, os mesmos sinais de interação e as mesmas ações.

## Componentes e padrões de tela

### Ícones, ações e entradas

- Use `NevIcon` e `NevIcons` como API de Lucide. Consolide 16 dp para ícones auxiliares, 20 dp para ações comuns e 24 dp para destinos e ações principais. O alvo interativo mínimo é de 48 × 48 dp, independentemente do glifo. Marque ícones decorativos para exclusão semântica. Dê rótulos localizados aos controles com ícone isolado.
- Use `NevAction`, `NevActionStrip`, `NevIconButton` e `NevPressable` para alinhar altura, cor e estados. O toque usa escala discreta e a ativação continua no soltar, com foco visível para teclado. Mantenha a ação destrutiva em vermelho. Disponha ações em coluna quando faltar espaço, com a dupla Gerar senha e Favorito lado a lado no editor.
- Use `NevField` e o tema de entradas para pesquisa, texto, formulário e senha. Faça as variantes compartilharem superfície, espaçamento, rótulo persistente, foco, erro contextual e espaço para a ação auxiliar. Preserve teclado, validação, autofill, privacidade do teclado e regras de revelação de cada fluxo. Senhas aparecem ocultas por padrão e só são reveladas por ação explícita.
- Use `NevChoice` para seleção, `NevSelector` com `pickNevOption` para opções, `NevToggleRow` para preferências binárias e `NevSlider` para ajuste contínuo. Use `NevActivityIndicator` para andamento e o menu Cupertino para seleção de texto. Mostre o valor atual e o estado semântico. [HIG › Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons) · [HIG › Text fields](https://developer.apple.com/design/human-interface-guidelines/text-fields)
- Use `solidAccent` e `onSolidAccent` nos fundos de ações principais e seleções. A primeira cor é o acento escolhido em opacidade integral. A segunda escolhe tinta clara ou escura pelo contraste. Reserve `palette.primary` para tinta de destaque em superfície neutra. Use painéis neutros nas opções inativas e transparência nos materiais flutuantes.
- Use `NevAction` para ações principais, secundárias, destrutivas, compactas e de cancelamento destacado. Use a variante sólida de Cancelar quando for a ação fixa do painel. Em pares com confirmação principal, use cancelamento secundário. Use `NevIconButton` para ações só de ícone e ligue o estado desabilitado à ausência de ação. Conserve alvos de 48 dp e sombras apenas nas superfícies que precisem de elevação.

### Cartões, listagens e leitura

- Use `Panel` como superfície de grupos e cartões. Compartilhe a geometria de linhas acionáveis, divisórias, placas de ícones e cabeçalhos. Permita densidade compacta e padrão pelo mesmo contrato visual.
- Separe Preferências de Aparência. No Cofre, busca e filtros alimentam a organização escolhida. Use inicial normalizada como padrão, com `#` para outros caracteres. A vista Geral usa uma lista contínua e a data de cadastro decrescente. A vista Por categoria usa cabeçalhos com o ícone da categoria e uma superfície neutra por grupo. Favoritos mantêm o filtro e o indicador na linha.
- No detalhe, apresente apenas campos preenchidos e preserve ações explícitas para revelar ou copiar. Mantenha as ações de mesmo nível em uma única família visual e destaque Excluir com discrição. Preserve a confirmação e a máscara de segredos. [HIG › Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables)
- Apresente o carrossel circular na ordem da lista filtrada, nos eixos horizontal e vertical. Use 420 dp em densidade padrão e 368 dp em modo compacto como alturas preferidas, adaptadas à área útil. Separe os planos pelo deslocamento, pela sobreposição das superfícies inteiras e pelo contorno. Mantenha o layout interno em tamanho fixo e interpole a escala visual em 100%, 95% e 92%, em torno do centro de cada credencial. Mantenha a largura do cartão e a rolagem interna dos campos. Derive a geometria das restrições da janela, densidade e texto ampliado. No vertical, deixe o arraste em áreas não interativas trocar de cartão. Ofereça controles acessíveis de rolagem em credenciais com excesso de conteúdo. Mantenha as ações de toque e a rolagem do eixo horizontal. Interrompa a mola pela posição em exibição e projete o destino pela velocidade de soltura. Prepare credenciais completas vizinhas na sessão. Preserve os textos e o estado dos cartões enquanto se deslocam. Troque a ordem da pintura quando os dois cartões centrais estiverem lado a lado. Ações, foco e semântica pertencem ao cartão central assentado. Proteja campos confidenciais e limpe revelações quando o deslocamento começar.
- Use a placa `ServiceBadge` com margem interna proporcional em lista, seleção, formulário e detalhe. Combine a tinta semântica da categoria com um símbolo Lucide de serviço quando disponível. Use o símbolo da categoria nas demais entradas e mantenha o nome do serviço como referência principal. Preserve a imagem e a cor escolhidas pelo usuário.

- Use `NevCredentialSurface` para degradês de três tons, com contraste calculado também sobre os campos translúcidos. Cores dos serviços é o padrão. A opção Cor do aplicativo usa o acento em toda credencial. Reserve círculos de 32 dp e ícones de 16 dp para ações auxiliares, com alvo de toque de 48 dp. Use `NevCredentialAction` com rótulos semânticos e preserve a confirmação de exclusão.
- Dê precedência à cor ou ao degradê do cartão individual sobre o padrão global. A opção Automática volta a seguir o padrão. Use o painel com prévia da credencial e escolha de tonalidade. Em cor sólida, derive o primeiro plano do contraste da tonalidade escolhida.
- Empacote ícones Lucide com IDs estáveis. No seletor manual, agrupe as opções, destaque a seleção com o acento e exponha o nome no toque assistivo. Use a escolha só na conta em que foi confirmada.

### Entrada, formulários e rolagem

- Separe a entrada em uma capa da marca e uma região curva de autenticação. Mantenha a ação de senha ao alcance do dedo e abra o formulário na mesma composição. Compacte a capa com teclado ou pouca altura e preserve primeiro acesso, texto ampliado e biometria nativa.
- Use `NevFormSections` para os grupos de cadastro e edição. `NevKeyTokens.formSectionGap` governa intervalo externo uniforme e `NevSpace.md` governa a distância entre campos dentro de um cartão. Condições de modelo acrescentam ou removem grupos completos. A pesquisa mantém uma posição estável na árvore para conservar a conexão com o teclado. Sua variante compacta usa placeholder em linha única e reserva a mesma altura para lupa, cursor e ação de limpar. O formulário usa o espaçamento do estilo entre seus grupos, sem o incremento usado nas demais telas.
- `NevScrollBehavior` aplica a inércia e os limites elásticos no aplicativo, inclusive em superfícies curtas. Movimento reduzido usa limites firmes e transições imediatas. No gesto de fechar um seletor, use a posição e a velocidade atuais até o painel sair e reduza o desfoque conforme ele desce. Reserve o gesto vertical ao puxador para manter a rolagem da lista independente. [HIG › Scroll views](https://developer.apple.com/design/human-interface-guidelines/scroll-views) · [HIG › Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets)

- Aplique `NevScrollEdges` dentro da área rolável antes de seu recorte. A curva de alfa de até 42 dp usa uma única camada condicional e reutiliza o shader quando a extensão efetiva fica estável. O conteúdo desvanecido mostra o mesmo fundo da tela ou da credencial. Desative a camada no alto contraste, na redução de transparência e durante o deslocamento da credencial. Preserve gestos, teclado e acesso ao primeiro e ao último item.
- Crie campos adicionais pelo nome, em janela curta. Insira o valor no bloco de campos nativos e mantenha ajustes de nome, confidencialidade e exclusão junto à entrada correspondente. Comece com confidencialidade ativada.

### Navegação e composição

- Preserve a ordem Cofre, Gerador e Configurações. Em largura compacta, use `FloatingDock` com largura disponível, margem segura, destinos equalizados e um único indicador proporcional à célula. Derive a ênfase dos rótulos e ícones da mesma posição visual e redirecione o indicador a partir da posição corrente em toques rápidos.
- No shell, o trilho começa hoje em 720 dp e se expande em 1.060 dp. Consolide os pontos de quebra por finalidade e diferencie largura total da janela de largura útil da coluna. `ScreenBody` usa 760 dp como teto de conteúdo. Use a largura disponível para recompor a tela, inclusive em paisagem e janela redimensionada.
- Reserve o espaço inferior da lista para a composição expandida. No Cofre, o botão circular começa acima da cápsula e desce para a direita quando a cápsula reduz a largura. Ambas as geometrias usam o mesmo progresso. Recolha a partir de 24 dp de rolagem e expanda ao voltar a 8 dp. Preserve teclado, área segura, Voltar e a navegação lateral em telas amplas.
- Use `ScreenHeading`, `SectionTitle` e `FeaturePage` para compartilhar alinhamento e hierarquia. Dê a cada destino um título principal. Use marca ou subtítulo adicional quando ele trouxer informação própria. [HIG › Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars) · [HIG › Layout](https://developer.apple.com/design/human-interface-guidelines/layout)

- Páginas secundárias entram por deslocamento curto e escala discreta, com resposta inversa na volta e sem fade genérico. O cadastro nasce acima do seletor de serviços e Voltar restaura o contexto de busca. Movimento reduzido mantém a mudança imediata. [Apple › Transições fluidas](https://developer.apple.com/documentation/uikit/enhancing-your-app-with-fluid-transitions)

### Modais e avisos

- Use `NevConfirmation` para decisões, com cartão central curto, contorno discreto, desfoque leve e ações separadas por divisória. Empilhe ações quando o texto estiver ampliado. Use `NevDialog` para formulários de escopo curto. Centralize na área segura e preserve teclado, rolagem e controles nativos.
- Use `pickNevOption` em painel inferior com largura integral em celulares, cantos superiores curvos, puxador e Cancelar sólido quando for a única ação fixa. O puxador acompanha o dedo e retorna com amortecimento quando o movimento é insuficiente para fechar. Use `NevSheetPage` quando o painel precisar de pesquisa, prévia ou confirmação. A área rolável mantém a escolha visível pelo sinal de seleção e usa ícones de categoria em tinta neutra.
- Abra o catálogo de serviços no painel inferior compartilhado, ocupando cerca de 88% da altura com teclado recolhido. Use título, pesquisa, ação de serviço personalizado, seção popular e catálogo. O editor abre acima do painel, que conserva consulta e posição ao voltar.
- No catálogo, preserve IDs estáveis, aliases, domínio público, categoria e cor de marca. Indexe os textos uma vez e desenhe os símbolos do catálogo sob demanda. Para incluir símbolos, verifique a origem e a licença, e valide semântica e contraste. Separe metadados de identificação dos ativos que podem ser distribuídos. Dê prioridade a nomes e domínios exatos, aplique prefixos e pequenas correções somente localmente e ofereça sugestões quando houver mais de uma identidade possível. Preserve escolhas manuais.
- Compartilhe o progresso da apresentação e do desfoque. Mantenha o filtro de tela na camada superior da pilha para que a confirmação também desfocalize o detalhe atrás dela. Nunca aplique um novo filtro a cada cartão em movimento. A pilha de credenciais entra por baixo da tela em 420 ms, com desaceleração amortecida e atraso sutil nos planos traseiros. No fechamento da credencial, inverta o mesmo progresso por até 420 ms. Desloque a pilha abaixo da borda inferior com escala e profundidade dos cartões preservadas, sem desvanecimento. Reduza o desfoque com o progresso da rota. Retome a partir da posição em exibição se a abertura ou o gesto forem interrompidos. Desative toque, foco, semântica e novas aberturas enquanto a pilha sai. Ao bloquear, retire o conteúdo protegido imediatamente, feche a pilha e limpe a revelação.
- Use `NevNoticeHost` e `showNevNotice` para retorno breve e genérico no topo da área segura. Comunique resultado e estado com ícone e texto. Um erro ou aviso que exija leitura ou ação permanece disponível até ser tratado ou dispensado. Resultados transitórios podem expirar quando a informação estiver disponível no contexto. Anuncie a mensagem ao TalkBack uma vez, sem expor credenciais, identificadores de contas ou conteúdo de arquivos.
- Use validação contextual para corrigir um campo, aviso de topo para resultados transversais e modal para uma decisão que realmente interrompa a tarefa. [HIG › Modality](https://developer.apple.com/design/human-interface-guidelines/modality) · [HIG › Feedback](https://developer.apple.com/design/human-interface-guidelines/feedback)

### Estados vazios, carregamento e erros

| Estado | Tratamento |
| --- | --- |
| Cofre sem contas | Explique a situação em uma frase e ofereça o caminho de cadastro. |
| Busca sem resultados ou filtro sem correspondências | Diga o que limitou o resultado e ofereça limpar a busca ou os filtros no contexto certo. |
| Processamento | Mantenha o layout estável, indique a operação e preserve ações independentes. Use progresso determinado quando o fluxo conhecer o avanço. Bloqueie somente a repetição da operação pendente. |
| Validação de entrada | Mostre a correção perto do campo, preserve a entrada permitida e torne a mensagem acessível. |
| Falha de operação | Mostre linguagem genérica e recuperável. Ofereça tentar novamente quando o fluxo permitir. Preserve os dados conforme o contrato da operação. |

Adote um bloco de estado compartilhado para ícone opcional, título, descrição curta e ação pertinente. A funcionalidade fornece o texto e decide quando mostrar cada estado. Use áreas de feedback acima do teclado quando necessário e respeite a política de conteúdo sensível.

- Use `NevColorGrid` para distribuir amostras em toda a largura. Use `NevColorEditor` no painel inferior para seleção bidimensional, espectro de matizes, prévia, sugestões e HEX validado. Ofereça ajuste por teclado e valores acessíveis aos leitores de tela. Mantenha mudanças em prévia até a confirmação. No cartão, apresente fundo, ícone, detalhes e texto como escolhas independentes. Mantenha as cores do logotipo oficial e aplique a cor de ícone escolhida ao fundo da placa quando há uma imagem. Use a mesma amostra de superfície e tinta no seletor e no detalhe. Compare o contraste do texto com os pontos do degradê e a superfície do campo. Avise abaixo de 4,5:1 e preserve a escolha explícita. [HIG › Color](https://developer.apple.com/design/human-interface-guidelines/color)
- No seletor de categorias do editor, ofereça criação em painel inferior com nome, Lucide, cores e prévia. Use a mesma placa na seleção, na gestão e no agrupamento. Ao excluir, ofereça transferência ou Sem categoria e preserve as contas. [HIG › Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets)

## Movimento e feedback

| Papel | Regra para a implementação |
| --- | --- |
| Pressionado e foco | Sinalize no início do toque. Confirme na ativação e permita cancelar antes dela. Use cor, tinta ou contorno, com cerca de 100 ms se houver interpolação. |
| Seleção e navegação | Use a transição base de 160 a 275 ms por estilo como ponto de partida. Mantenha seleção semântica imediata e retome o indicador pelo valor visível. |
| Entrada e saída de um modal ou página | Use deslocamento curto e opacidade com desaceleração na entrada. Preserve o eixo e a origem na saída. Centralize a curva e a duração no tema, com reversão sincronizada nas camadas do modal. |
| Gesto direto | Acompanhe o deslocamento enquanto o dedo está na tela. Retome do valor em exibição, preservando a velocidade no término quando ela importar. Use mola amortecida em controles manipuláveis que já tenham finalidade e ofereça alternativa acionável. |
| Movimento reduzido | Use `MediaQuery.disableAnimationsOf`. Mostre a mudança essencial imediatamente ou por uma transição curta de opacidade, com geometria estável e sem deslocamento, ressalto ou desfoque animado. |
| Feedback tátil | Use a preferência existente e `NativeFeedback`. Reserve o pulso para seleção ou conclusão significativa. Associe-o ao evento correspondente e ofereça resposta visual e semântica mesmo com a vibração desligada. |

Use curvas e tempos compartilhados para estados equivalentes. Evite reiniciar transições de navegação ao receber nova entrada e evite animação ornamental contínua. Prefira transformações e opacidade a recalcular o layout ou animar o desfoque quando atenderem à mesma necessidade. Acompanhe desfoque, rolagem, abertura de modais e trocas rápidas em modo profile no Android. Meça o tempo de quadro de acordo com a taxa real de atualização do aparelho. Durante fechamento por botão ou gesto, compartilhe o progresso entre deslocamento e fundo. Isole a pintura do conteúdo móvel e reutilize os filtros de desfoque quantizados. Mantenha uma camada ativa por pilha. O bloqueio de sessão sempre tem prioridade sobre a apresentação. [HIG › Motion](https://developer.apple.com/design/human-interface-guidelines/motion) · [Apple Design › resposta, interrupção e movimento reduzido](https://github.com/emilkowalski/skills/blob/8191efe18fc813cc77854c0b7dc10960d18130fa/skills/apple-design/SKILL.md)

O fundo do Cofre usa um campo de cores abstrato. A aparência pode seguir o acento ou uma tonalidade ambiental própria, com prévia estática e aplicação imediata. `NevVaultBackdrop` pinta toda a área disponível do Cofre, sob o conteúdo e as áreas seguras. O shader combina três campos de influência amplos e suaves em uma passagem de pintura isolada. Mantenha baixa a intensidade cromática junto às áreas de leitura e aos controles. As posições percorrem trajetórias cíclicas contínuas. Derive todas as tonalidades do matiz escolhido, incluindo cores neutras, e transicione somente a paleta. Pause ao sair do Cofre, ao cobri-lo por uma rota e ao sair do primeiro plano. Na opção estática e no movimento reduzido, exiba o campo sem deslocamento. Na lista, avalie a cor personalizada do glifo sobre a placa composta. Use uma placa neutra e compacta quando o contraste ficar abaixo de 3:1.

## Responsividade e acessibilidade

- Valide janela compacta a partir de 320 dp, largura intermediária e trilho expandido. Inclua paisagem, teclado aberto, nomes longos em pt-BR, barras do sistema e navegação por gestos do Android.
- Valide o texto ampliado até 200% com `TextScaler`. Mude a composição antes de limitar linhas nos elementos essenciais. Preserve áreas de toque e foco visíveis, uma ordem de leitura coerente, rótulos de controles, estado de seleção e alternativa para gestos.
- Use contraste mínimo de 4,5:1 para texto comum e 3:1 para texto grande, formas funcionais e indicadores de foco quando essenciais para reconhecer o controle. Confira todas as aparências e acentos representativos, incluindo hexadecimais muito claros ou escuros e superfícies com conteúdo atrás.
- Exercite TalkBack, teclado, feedback tátil desligado e movimento reduzido. Use alternativa opaca quando contraste ou desempenho exigirem. Proteja segredos também na árvore semântica e nos avisos. [HIG › Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) · [Android Developers › Acessibilidade](https://developer.android.com/guide/topics/ui/accessibility/apps)

## Auditoria anterior ao redesign

Inspeção estática do Flutter e dos testes existentes. Os efeitos em contraste, legibilidade e desempenho precisam de verificação visual no Android na etapa de implementação.

| Prioridade | Evidência atual | Ação para a etapa visual |
| --- | --- | --- |
| Alta | `_AccountTile` limita o identificador a uma linha em ambas as densidades e limita também o nome do serviço. O Cofre já empilha favoritos com fonte maior, mas conserva esses limites. `NevChoice` limita o rótulo a duas linhas mesmo com fonte ampliada. | Permitir quebra em largura ou escala restrita e conferir identificadores e rótulos longos. [Cofre](../lib/features/vault/vault_screen.dart) · [Escolhas](../lib/core/design_system/nev_choice.dart) |
| Alta | O desbloqueio e a busca do Cofre usam `NevField`. O editor usa `TextFormField` diretamente, e os seletores de serviço e cor usam `TextField`. Ações do Gerador, editor e segurança usam `FilledButton` em paralelo às variantes de `NevAction`. | Compartilhar superfície, medidas e estados de campo e ação. Preservar validação, foco, seleção e comportamento dos controles Flutter. |
| Média | `ScreenBody` usa margens de 20/32 dp e ponto de quebra de 700 dp. O Cofre calcula margem própria com piso 18 dp. O shell muda navegação em 720/1.060 dp, e o cabeçalho de marca do shell só aparece no Gerador. | Unificar os alinhamentos e revisar os cabeçalhos entre destinos. Nomear os pontos de quebra conforme sua função antes de alinhar valores. [Componentes](../lib/core/design_system/components.dart) · [Shell](../lib/app/nevkey_shell.dart) |
| Média | `Panel` tem iluminação diagonal padrão. Placas de serviço adicionam gradiente, e o Gerador, por meio de `_BrandBar`, e a abertura têm tratamentos de marca próprios. | Concentrar os efeitos em variantes justificadas e comparar a hierarquia nos três temas e estilos. |
| Média | O indicador da cápsula retoma a posição atual. A transição do conteúdo da aba reinicia em `forward(from: 0)` e a troca de tema tem 200 ms definidos no app. | Manter a continuidade já existente na cápsula e unificar os papéis de movimento sem reinício abrupto no conteúdo. |
| Média | O Cofre tem estados vazios contextuais. A abertura usa indicador de progresso próprio, o editor usa texto de operação e os avisos de topo usam temporização geral, com exceção de erro. | Compartilhar a apresentação de progresso e estados vazios. Definir persistência do aviso pela necessidade de leitura ou ação. |

A base já oferece seletor e confirmação no mesmo sistema de modais, desfoque sincronizado, área segura, acessibilidade na seleção, proteção imediata no bloqueio e temas personalizáveis. Preserve esses comportamentos durante a consolidação.

## Componentes compartilhados

| Família | Ponto de partida e responsabilidade |
| --- | --- |
| Layout e cabeçalhos | Evolua `ScreenBody`, `ScreenHeading`, `SectionTitle` e `FeaturePage` para margens, largura útil, hierarquia e rodapés. Compartilhe os tokens com o Cofre sem substituir sua lista rolável. |
| Cartões, linhas e placas | Use `Panel`, `IconTile` e uma linha acionável compartilhada para aparência e semântica em Configurações e nos seletores. Use a mesma base visual nas linhas do Cofre. Mantenha `ServiceBadge` ligado ao catálogo do Cofre, consumindo geometria e paleta de papéis do design system. |
| Controles de entrada e ação | Estenda `NevField` e suas variantes para formulários. Alinhe `NevAction`, `NevActionStrip` e o tema de `FilledButton`. Reaproveite `NevChoice`, `NevSelector`, switches e sliders com seus comportamentos de plataforma. |
| Feedback e estados | Evolua `NevNoticeHost` e compartilhe a apresentação de vazio, progresso, erro contextual e operação em curso entre funcionalidades. |
| Camadas e movimento | Concentre os papéis de elevação, desfoque e movimento em `NevKeyTokens`, `GlassSurface` e nas primitivas de transição. Deixe `FloatingDock`, o trilho e o vínculo com a sessão sob responsabilidade de `lib/app`. |

## Plano aprovado de redesign

| Etapa | Entrega | Critério de saída |
| --- | --- | --- |
| 1. Linha de base | Catalogue os fluxos e estados, capture a interface em ambiente fictício e registre contraste, foco, geometria e pontos de inconsistência. | Evidências em larguras e temas representativos, com prioridades confirmadas. |
| 2. Fundação visual | Consolide os papéis de cor, tipografia, espaçamento, forma e movimento. Demonstre as variantes de painel, campo, ação, linha e estado em testes ou protótipos isolados. | Mesmas semânticas nos estilos Classic, Minimal e Express e nos temas claro, escuro e AMOLED. Acentos representativos e extremos conferidos. |
| 3. Shell e sobreposições | Uniformize cabeçalhos e margens, cápsula, trilho, FAB, avisos, seletores e modais. | Toques rápidos, Voltar, teclado, foco, continuidade do indicador e uma camada de desfoque por pilha verificados. |
| 4. Fluxo do Cofre | Aplique os componentes à lista, acesso rápido, busca, filtros, seletor de serviços, cadastro, edição, detalhe e confirmação de exclusão. | Estados vazios e de erro cobertos. Identificadores longos legíveis. Campos declarativos e informações legadas preservados. |
| 5. Gerador e Configurações | Alinhe resultado, controles, ações, aparência, paleta, feedback e a apresentação das opções de segurança e backup. | Uso consistente de ações, campos e linhas, com as preferências e o seletor de arquivos preservados. |
| 6. Primeiro acesso e desbloqueio | Integre a abertura própria do NevKey ao sistema de tipografia, formulário, erros e operação em curso. | Fluxos de primeiro acesso, desbloqueio, fallback e retorno do teclado verificados com sessão fictícia. Diálogo biométrico nativo e ocultação imediata ao bloquear preservados. |
| 7. Validação integrada | Percorra todos os fluxos com dados fictícios, compare com a linha de base e registre resultados em `docs/VALIDATION.md` e `CHANGELOG.md`. | Checklist preenchido, análise e testes aprovados, e verificações de dispositivo realizadas quando houver Android disponível. |

O escopo de implementação visual preserva criptografia, persistência, biometria, senha mestra, backup, restauração, clipboard, sessão e funcionamento offline. As evidências usam instalações fictícias isoladas ou testes em memória.

## Checklist obrigatório de validação visual

- [ ] Consultei este documento, usei `$apple-hig` e `$apple-design` e comparei a alteração com as telas do mesmo fluxo.
- [ ] Usei componentes e tokens compartilhados e documentei qualquer exceção. Validei alinhamento, densidade, proporção, hierarquia, textos úteis e a ação principal.
- [ ] Conferi Claro, Escuro, AMOLED e Sistema, os estilos afetados, o azul padrão e acentos representativos. Verifiquei contraste sobre a superfície final e seleção identificável além da cor.
- [ ] Conferi 320 dp, largura ampla, paisagem, texto até 200%, strings longas em pt-BR, teclado e áreas seguras. As ações continuam alcançáveis e os elementos essenciais permanecem legíveis.
- [ ] Conferi alvos de 48 × 48 dp, foco visível, ordem de leitura, rótulos, seleção, mensagens e alternativas a gestos. Exercitei TalkBack em Android quando disponível e confirmei a ausência de segredos nos estados mascarados e nos avisos.
- [ ] Exercitei estados vazio, busca sem resultados, andamento, sucesso, erro e desabilitado pertinentes. Conferi ações repetidas, saída de modais, navegação de retorno e conteúdo protegido removido imediatamente no bloqueio.
- [ ] Conferi início do feedback, transições interrompidas, movimento reduzido, feedback tátil desligado e sincronização das camadas. Medi o desempenho no Android quando a alteração afetou composição ou animação e havia dispositivo disponível.
- [ ] Executei `dart format lib test`, `flutter analyze` e `flutter test`. Registrei as verificações físicas aplicáveis, limitações e evidências com dados fictícios. Atualizei a documentação e o histórico quando a mudança alterou um padrão.

## Referências de decisão

- `$apple-hig` orienta a hierarquia entre conteúdo e controles, o tratamento de materiais por função, a adaptação às restrições reais de layout, as escolhas de componente, a leitura ampliada e a previsibilidade do feedback. Use as páginas correspondentes ao revisar cada fluxo. [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- `$apple-design` orienta a resposta ao toque, o redirecionamento de movimento, a relação entre gesto e velocidade, o uso comedido de efeitos e feedback, e a alternativa com movimento reduzido. Traduza esses princípios às primitivas Flutter e valide o resultado no Android. [Apple Design](https://github.com/emilkowalski/skills/blob/8191efe18fc813cc77854c0b7dc10960d18130fa/skills/apple-design/SKILL.md)

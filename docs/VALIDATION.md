# Validação

## Etapa 11 · 0.11.0-dev.1+13

- O ponto de restauração `nevkey-pre-etapa-11` aponta para `ff29092`. O Flutter Analyze terminou sem apontamentos. Na rodada final, 47 testes passaram com dados fictícios. A consulta externa opcional da Amazon ficou desativada. A rodada inicial incluiu o teste cronometrado de busca já existente, que foi excluído da seleção final.
- Os testes cobriram nomes, aliases, erros curtos e conflitos; seleção de categoria e filtro no editor; ordem, transferência atômica e falha de gravação; backups e instantâneos v1 a v6; mascaramento, bloqueio, teclado, texto ampliado, temas e fechamento dos painéis e do carrossel.
- O catálogo local tem 1.000 serviços únicos e 809 logotipos empacotados. 191 serviços têm metadados e usam símbolo genérico quando cabível. Outlook e CIEE seguem sem arquivo de marca distribuído, conforme a Etapa 10. Os domínios foram verificados como entradas locais do catálogo, sem varredura externa. [Fontes e condições de uso dos ativos](../assets/brands/SOURCES.json)
- As referências `$apple-hig` e `$apple-design` orientaram os painéis de seleção, a prévia e o aviso de contraste sem substituição da cor explícita e a continuidade entre gesto, desfoque e fechamento. [Design System](DESIGN_SYSTEM.md)
- A compilação release offline, o alinhamento e a verificação das assinaturas v2 e v3 passaram. O APK declara `br.com.nevkey`, versão `0.11.0-dev.1`, código `13` e ABI `arm64-v8a`. Certificado e permissões conferem com o APK da Etapa 10. O manifesto mantém `allowBackup=false` e desativa tráfego em texto claro. O `MainActivity` compilado aplica `FLAG_SECURE` antes de inicializar a interface e mantém o bloqueio de capturas de recentes nas versões compatíveis. SHA-256 do APK `79fcce1a2d3f16b1ce924ad5c891a59bc719f7a2f0ddba1fced2ddd1a9963928`.
- Sem instalação, consulta ao ADB, validação física, emulador ou capturas. A avaliação de FPS a 60 Hz e 120 Hz depende do aparelho. Nenhum dado real foi utilizado.

## Etapa 10 · 0.10.0-dev.1+12

- `nevkey-pre-etapa-10` aponta para `9c59f5c`. O Flutter Analyze passou sem apontamentos. A suíte relevante aprovou 50 testes, com a consulta externa à Amazon desativada neste ensaio.
- Os testes com dados fictícios cobriram organização e preferências, interrupção do carrossel vertical, mascaramento durante o gesto, cor e ícone individuais, campo adicional integrado, tom ambiental independente e restauração de backup v5. A regressão manteve a leitura dos payloads anteriores.
- A auditoria encontrou 129 entradas na origem, 193 novas e 322 no total. Validou 279 imagens de marca, 98 ícones Lucide, 384 domínios no índice e a ausência de colisões exatas de nome, alias ou domínio. A verificação de domínios examinou normalização e associação local. O PNG truncado do gov.br foi substituído pelo original íntegro.
- O catálogo inclui os nomes e domínios de Outlook e CIEE. A inclusão do ícone Outlook exige autorização expressa da Microsoft. A redistribuição do logotipo institucional do CIEE ficou pendente por falta de licença verificável. As 43 entradas sem logotipo empacotado podem usar seleção manual. [Fontes do catálogo](../assets/brands/SOURCES.json) · [Diretrizes da Microsoft](https://www.microsoft.com/en-us/legal/intellectualproperty/trademarks) · [Portal do CIEE](https://portal.ciee.org.br/)
- O APK ARM64 foi compilado, alinhado e assinado. O pacote `br.com.nevkey` declara versão `0.10.0-dev.1`, código `12`, as mesmas permissões e o certificado da Etapa 09. SHA-256 `d903aa47471af0ad77c6efb685354b6ad7025de05c5afac5fbeec69969e6c4cf`. A instalação e os testes físicos, visuais e de desempenho ficaram reservados ao usuário, conforme solicitado.

## Etapa 09 · 0.9.0-dev.1+11

- O ponto de restauração `nevkey-pre-etapa-09` aponta para `9293ea9`. O Flutter Analyze concluiu sem apontamentos. A suíte local registrou 46 testes aprovados. A consulta real à Amazon ficou fora desta rodada local.
- Os testes de widget com dados fictícios verificaram altura constante, volta circular e mascaramento no carrossel, ordem e filtros, painel de serviços e busca retomada, teclado, texto ampliado, movimento reduzido, quatro modos de aparência e restauração das preferências visuais. A regressão de persistência e segurança incluiu leitura e restauração dos formatos existentes.
- A borda usa pintura direta de gradiente no próprio viewport, em substituição ao filtro da Etapa 08. O fundo abstrato tem pintura independente e uma versão estática. Os testes físicos, visuais e de desempenho desta etapa ficaram reservados ao proprietário, conforme solicitado.
- O APK ARM64 foi compilado, alinhado e assinado localmente. O manifesto declara `br.com.nevkey`, versão `0.9.0-dev.1` e código `11`, com as mesmas permissões da Etapa 08. O certificado corresponde ao da instalação verificada na etapa anterior. O SHA-256 do APK é `bf96b8f61a91aa92e43599f948a78771c6bfbd3a31867c2e2949792bdfd29191`.

## Etapa 08 · 0.8.0-dev.1+10

### Escopo e decisões

| Solicitação | Resultado |
| --- | --- |
| 01 · Pilha de cartões | Cartão central em primeiro plano, bordas das contas vizinhas atrás dele e transição contínua de posição, escala e desfoque. Só a conta selecionada monta o detalhe. As prévias usam marcas e nomes públicos do catálogo, com cache restrito às vizinhas. O gesto retira imediatamente a revelação. |
| 02 · Credenciais | `NevCredentialSurface` deriva o degradê do acento e preserva contraste. `NevCredentialAction` uniformiza ações Lucide com área de toque, rótulos semânticos e confirmação de exclusão. |
| 03 · Logotipos | Catálogo local de 126 serviços, com Amazon, GOV.BR e cobertura de nomes, aliases e domínios. A consulta HTTPS do próprio site usa favicons, manifesto e metadados, com validação e persistência cifrada v4. |
| 04 · Cancelar | O seletor compartilhado usa uma cápsula arredondada e translúcida. O gesto anterior de fechar permanece disponível. |
| 05 · Movimento | `pushNevKeyPage` usa deslocamento direcional e profundidade discreta, com padrões em `NevMotion`. Voltar do cadastro retorna ao seletor com a busca preservada. O movimento reduzido encurta a apresentação. |
| 06 · Personalização | Configurações organizadas em Personalização, Cofre e serviços, Opções de segurança e Sobre. Paleta de 41 cores em oito famílias, hexadecimal, prévia, quatro modos e restauração visual. `NevVisualOptions` aplica densidade, intensidade do degradê e transparência. |
| 07 · Formulários | `NevFormSections` reduz a distância entre seções para o token de espaçamento do tema e preserva o espaço interno de cada grupo. |
| 08 · Extremidades | `NevScrollEdges` limita o desfoque progressivo às faixas de 24 dp e aos recuos seguros aplicáveis junto ao cabeçalho e ao rodapé fixos. O gradiente assume o efeito quando o filtro está indisponível. Alta legibilidade e redução de transparência evitam o filtro. |
| 09 · Pesquisa | O campo compacto de uma linha usa a mesma altura com texto, cursor, lupa, botão de limpar ou placeholder. A causa era a decoração de rótulo com espaço reservado dentro do campo compacto. |
| 10 · Fundo do Cofre | `BlueprintBackdrop` usa iluminação radial de baixa intensidade, derivada do acento, na região do título. O cabeçalho conserva a geometria. |

`apple-hig` orientou hierarquia, contraste, rótulos das ações e uso de material junto aos controles fixos. `apple-design` orientou a continuidade do seletor ao editor, a reversão da transição e a mola interrompível do carrossel. [Design system](DESIGN_SYSTEM.md) · [Apple HIG](https://developer.apple.com/design/human-interface-guidelines/motion) · [UIKit](https://developer.apple.com/documentation/uikit/enhancing-your-app-with-fluid-transitions)

### Evidências e verificação local

- A tag `nevkey-pre-etapa-08` aponta para `f8c3f5a`. As imagens comparativas usam a mesma amostra fictícia em memória em 390 × 844 dp. Para gerar as capturas atuais, execute `test/visual_evidence_test.dart` com `NEVKEY_VISUAL_EVIDENCE` apontando para a pasta de saída e `NEVKEY_REFINEMENT_EVIDENCE=1`. A proteção de captura do Android permaneceu ativa durante os testes no Samsung.
- Formatação, `flutter analyze` sem apontamentos e 47 testes aprovados com `NEVKEY_LIVE_LOGO_TEST=1`. O teste com o transporte de produção consultou o favicon oficial da Amazon Brasil e validou a conversão de ICO. Os demais cenários usam dados fictícios e verificam foco da busca, transições, teclado, semântica, os quatro temas, cor hexadecimal, restauração visual, fonte ampliada, tela estreita, movimento reduzido, catálogo local, cancelamento de DNS obsoleto, destinos proibidos e validação de imagens.
- Os testes de regressão cobrem cifragem, migrações v1–v4, backup e restauração v4 offline, bloqueio em segundo plano, biometria simulada e deduplicação. A busca de logotipos vem desligada. `INTERNET` foi a única permissão de distribuição acrescentada, para essa função. O manifesto rejeita tráfego em texto claro. As bibliotecas existentes atendem o recurso. [Arquitetura](ARCHITECTURE.md) · [Segurança](SECURITY.md) · [Fontes dos logotipos](../assets/brands/SOURCES.json)

### Desempenho físico em modo profile

Duas rodadas por versão no mesmo Samsung SM-S947B, Android 17, com 1080 × 2340 px, 450 dpi, escala de fonte 0,9 e escalas de animação Android 1,0. As versões usaram pacotes isolados ARM64 com duas contas fictícias e um campo personalizado. Cada rodada mediu três aberturas a frio e repetiu o mesmo roteiro de 12 toques entre abas, filtro de categoria, detalhe e teclado. A primeira execução da candidata, com uma conta, serviu para verificar o roteiro e ficou fora da tabela.

| Métrica | 0.7.0, rodadas 1 / 2 | 0.8.0, rodadas 1 / 2 |
| --- | ---: | ---: |
| Abertura a frio, mediana | 271 / 251 ms | 255 / 254 ms |
| Abertura a frio, faixa conjunta | 249–302 ms | 253–256 ms |
| `Animator::BeginFrame`, p95 | 4,96 / 4,17 ms | 4,13 / 4,07 ms |
| `Animator::BeginFrame`, máximo | 12,96 / 11,31 ms | 7,69 / 7,81 ms |
| `GPURasterizer::Draw`, p95 | 9,45 / 9,64 ms | 10,34 / 10,12 ms |
| `GPURasterizer::Draw`, máximo | 16,67 / 14,74 ms | 15,46 / 14,79 ms |
| PSS após o desbloqueio | 497,1 / 483,7 MiB | 478,8 / 484,8 MiB |
| Tamanho do APK ARM64 assinado | 19.004.011 bytes | 19.803.897 bytes (+4,2%) |

O p95 de rasterização subiu entre 0,48 e 0,89 ms no roteiro. O maior pico das duas rodadas caiu de 16,67 para 15,46 ms. As trilhas dos picos atuais concentram tempo em `SurfaceFrame::Submit`, com `Canvas::saveLayer` em alguns quadros e espera por superfície em outros. A atribuição a um widget específico ficou indeterminada. O roteiro mede etapas do motor Flutter, o PSS é uma leitura pontual, e o tamanho mede o APK inteiro. O catálogo renderiza as linhas sob demanda, e o desfoque das extremidades se limita à área de transição.

### Validação física

- O Samsung executou trocas rápidas de abas, filtro, botão Cancelar, detalhe e abertura do teclado no pacote fictício. `FLAG_SECURE` permaneceu ativo. O carrossel passou nos dois sentidos e retirou a revelação da senha fictícia ao deslocar o cartão.
- Voltar do formulário restaurou a busca no seletor de serviços. Na trilha específica do carrossel, com os mesmos dois gestos do ensaio anterior, o p95 do Animator foi de 2,48 para 2,41 ms. O p95 de rasterização foi de 14,12 para 8,54 ms e o máximo, de 20,31 para 17,37 ms. Essa linha de base do carrossel vem da Etapa 07.
- Quatro gestos iguais de rolagem no editor do Instagram mantiveram o último grupo acessível e o botão Salvar ativo. O p95 de rasterização passou de 3,51 para 4,67 ms e o máximo de 5,89 para 12,76 ms. O p95 do Animator ficou em 1,74 e 1,75 ms, respectivamente. Nos três maiores quadros da versão atual, `Canvas::saveLayer` ocupou 9,24–9,72 ms. A medição inclui toda a composição do editor. O efeito de borda tem uma variante em gradiente para redução de transparência. O log do processo fictício ficou sem erros de shader ou overflow nesse percurso.
- A busca de logotipos apareceu desligada na instalação isolada. Após ativação, o editor da conta fictícia consultou o domínio público da Amazon Brasil e aplicou o favicon. A marca continuou disponível após salvar, desligar a consulta e reiniciar. As preferências de degradê, densidade e transparência persistiram após reiniciar. A confirmação de restauração repôs os padrões de aparência.
- TalkBack em voz alta e autenticação biométrica com presença física ficam pendentes. Os testes Flutter verificam a semântica e a autenticação simulada. A importação da galeria usa uma amostra fictícia em um canal simulado. A interação física com a galeria pessoal ficou fora do ensaio.

### Instalação no Samsung

- O `adb install -r` atualizou `br.com.nevkey` do código 9 para o 10 e manteve o identificador Android `10531`, a data da primeira instalação e o certificado SHA-256 `534450c19fc568dafda8245541d8dddaa749bfb9e5674926c660a41af40f6922`.
- O APK instalado corresponde ao SHA-256 `ef28c0cb3934943d4f0f6d54a5fbf3be212161884a1cf27d5eb7c62abfefc325`. A atividade resolveu pelo iniciador, o cofre principal permaneceu fechado e os dois pacotes fictícios ficaram desativados. O manifesto de distribuição mantém a biometria, a exclusão de backup Android e o bloqueio de tráfego em texto claro.

## Etapa 07 · 0.7.0-dev.1+9

### Linha de base e verificações locais

- A tag `nevkey-pre-etapa-07` aponta para `5f9717f`, que registra o estado entregue na versão 0.6.1. Para reproduzir as capturas de 390 × 844 dp, execute `test/visual_evidence_test.dart` com `NEVKEY_VISUAL_EVIDENCE` e `NEVKEY_REFINEMENT_EVIDENCE=1`. A comparação usa a mesma amostra fictícia em memória. Mostra a entrada, o detalhe, o acréscimo de marcas, os formulários, o seletor e os dois estados da cápsula.
- Formatação e `flutter analyze --no-pub` concluíram sem apontamentos. Os 44 testes com evidências habilitadas verificam digitação contínua, limpeza e busca combinada com filtros, navegação do carrossel com ocultação durante o gesto, fonte ampliada, teclado, redução de movimento, confirmação, painel, temas e importação de imagem fictícia via canal simulado.
- A abertura surge por ação explícita da senha, sobre a mesma composição, com primeiro acesso e tentativa biométrica automática preservados. O catálogo estático contém 27 marcas de fontes documentadas. A suíte cobre aliases, domínios conflitantes, regras do transporte simulado, bloqueio de endereços privados, formatos inválidos, cifra, deduplicação, migração e restauração v4 offline. A distribuição usa as bibliotecas existentes. [Arquitetura](ARCHITECTURE.md) · [Segurança](SECURITY.md)
- `apple-hig` orientou a estabilidade da pesquisa, as duas áreas da entrada, os materiais funcionais e as ações acessíveis do detalhe. `apple-design` orientou a resistência elástica, a transferência de velocidade no seletor e a mola interrompível no carrossel. O gesto horizontal opera fora da árvore de rolagem vertical do detalhe, mantendo revelar, copiar e editar independentes do deslocamento. [Design system](DESIGN_SYSTEM.md)

### Desempenho físico em modo profile

Os APKs isolados ARM64 executaram no SM-S947B em Android 17, a 1080 × 2340 px e 450 dpi, com fonte 0,9 e escalas de animação Android 1,0. Ambos repetiram abertura a frio, desbloqueio fictício, 12 toques entre abas, seletor, detalhe e teclado. O cenário equivalente usou uma conta fictícia com o mesmo campo personalizado. A pressão de memória é o PSS do processo após o desbloqueio, no mesmo ponto do roteiro.

| Medida | 0.6.1 repetida | 0.7.0 |
| --- | ---: | ---: |
| Abertura a frio, mediana de três | 274 ms | 271 ms |
| Abertura a frio, faixa | 264–314 ms | 270–273 ms |
| Desbloqueio até o detector de Cofre | 2.771 ms | 2.838 ms |
| `Animator::BeginFrame`, p95 / máximo | 3,92 / 13,01 ms | 4,62 / 15,89 ms |
| `GPURasterizer::Draw`, p95 / máximo | 9,72 / 17,75 ms | 8,20 / 20,55 ms |
| Memória PSS após desbloquear | 483,6 MiB | 474,9 MiB |

O p95 da rasterização caiu 15,6% e o do Animator subiu 0,70 ms. O pico de rasterização subiu 2,80 ms. O PSS observado caiu 8,7 MiB. A medição de desbloqueio inclui o atraso do UIAutomator. Cada percentil descreve uma passagem pelo roteiro, e cada PSS é uma observação no processo profile. Os tempos são durações de etapas do motor Flutter.

### Testes físicos e instalação

- No cofre isolado, a digitação contínua de uma consulta conservou o foco enquanto a lista mudava. O botão de limpeza restabeleceu o Cofre. O painel de categorias fechou pelo puxador. A ampliação a 200%, o formato compacto e o retorno elástico com o cofre vazio foram verificados por teste Flutter.
- Duas contas fictícias permitiram deslizar entre cartões nos dois sentidos. A senha explicitamente revelada desapareceu no deslocamento e continuou mascarada ao voltar. A sequência física de gestos registrou p95 de 2,48 ms no Animator e 14,12 ms na rasterização, com máximos respectivos de 10,23 ms e 20,31 ms. Essa sequência avalia apenas o carrossel da Etapa 07.
- Uma marca escolhida no catálogo permaneceu na conta após reiniciar e desbloquear. O controle de consulta externa apareceu desativado na versão de teste e `FLAG_SECURE` permaneceu ativo. A galeria foi exercitada com imagem fictícia via canal simulado e o seletor nativo foi compilado. A leitura em voz alta pelo TalkBack e a autenticação biométrica física autorizada pelo proprietário ficaram fora deste ensaio.
- O APK ARM64 de distribuição preserva `allowBackup=false`, as regras Android de extração e `USE_BIOMETRIC`, com `INTERNET` ausente. A atualização `adb install -r` passou do código 8 para o 9 no pacote `br.com.nevkey`. O certificado, o identificador Android e a data da primeira instalação foram preservados. A atividade ficou disponível no iniciador. O cofre principal permaneceu fechado e os pacotes de teste foram encerrados e desabilitados. SHA-256 do APK `C4D5034AB56B7AD4B2A2CB76343342DC74A7BCD15C803D06039C7A0EAE7EA9B8`.

## Refinamento da Etapa 06 · 0.6.1-dev.1+8

### Restauração e evidência visual

- A tag local `nevkey-pre-refinamento-06`, no commit `b21bd5a`, registra o código da versão 0.6.0 antes do refinamento. Para gerar as vistas atuais, execute `test/visual_evidence_test.dart` com `NEVKEY_REFINEMENT_EVIDENCE=1` e `NEVKEY_VISUAL_EVIDENCE` apontando para a pasta de saída. As imagens anteriores e atuais usam o cofre fictício de widgets a 390 × 844 dp. A comparação inclui alerta, seletor de categorias, formulário e temas, além do editor de campo confidencial e dos dois estados da cápsula.
- `apple-hig` orientou as ações proporcionais do alerta, o vermelho da ação destrutiva, o uso limitado de desfoque e o painel ancorado no rodapé. `apple-design` orientou o gesto direto, o retorno por mola, o feedback de toque discreto e a continuidade do indicador. A implementação aplica esses princípios aos componentes compartilhados do Flutter. [Design system](DESIGN_SYSTEM.md)

### Testes locais e segurança

- `dart format lib test` e `flutter analyze --no-pub` passaram. `flutter test --no-pub` passou nos 37 testes da suíte com as evidências habilitadas. Os testes exercitam a abertura e o fechamento de diálogos, o arraste curto e longo do painel, a transformação da cápsula, toques consecutivos, os quatro modos de aparência, texto a 200%, teclado, layout estreito e navegação lateral.
- Os testes criam, editam e excluem campos fictícios, verificam ocultação e revelação e conferem cifragem, gravação, reabertura e restauração do conteúdo v3. A leitura de registros e backups v1 e v2 continua coberta. Os componentes de biometria, senha mestra, bloqueio, SQLite, Keystore, criptografia e envelope do backup permanecem em uso. O APK de distribuição segue sem permissão `INTERNET`. [Segurança](SECURITY.md)

### Verificações funcionais no Samsung

- Na instalação isolada do SM-S947B, com Android 17, um campo fictício nasceu confidencial, ficou oculto no detalhe, apareceu após a ação explícita de revelar e voltou a ser ocultado. O campo permaneceu salvo e oculto após encerrar o processo e desbloquear novamente. O nome e o conteúdo ficaram fora da listagem do Cofre. Os nomes dos editores apareceram nas dicas de acessibilidade do Android.
- Em paisagem, os controles do trilho lateral e o detalhe permaneceram utilizáveis. A janela da instalação isolada manteve `FLAG_SECURE`, e a orientação original foi restaurada. A validação de acessibilidade usou a árvore Android e os testes semânticos e de texto ampliado do Flutter. A leitura em voz alta pelo TalkBack não foi aferida.

### Desempenho em modo profile

Os dois APKs profile ARM64 usaram o mesmo motor Flutter, o mesmo SM-S947B e instalações isoladas. O roteiro rodou a 1080 × 2340 px, 450 dpi, escala de fonte de 0,9 e três escalas de animação Android em 1,0. Passou por 12 toques entre abas, abertura e fechamento do seletor de categorias e do detalhe, e abertura de formulário com o teclado. A abertura a frio encerrou o processo antes de cada `am start -W`.

| Medição | 0.6.0 histórico | 0.6.0 repetida | 0.6.1 |
| --- | ---: | ---: | ---: |
| Abertura a frio, mediana de 3 | 246 ms | 264 ms | 278 ms |
| Abertura a frio, faixa | 246–259 ms | 261–343 ms | 274–348 ms |
| Abertura a frio, mediana de 7 aberturas alternadas | — | 274 ms | 273 ms |
| Abertura a frio, faixa das aberturas alternadas | — | 258–327 ms | 267–327 ms |
| `Animator::BeginFrame`, p95 | 3,58 ms | 4,09 ms | 4,16 ms |
| `GPURasterizer::Draw`, p95 | 9,43 ms | 9,76 ms | 9,57 ms |
| Rasterização, máximo | 18,96 ms | 18,69 ms | 16,44 ms |

O ensaio exploratório incompleto apontou custo alto de rasterização. A revisão limitou os níveis do desfoque de fundo e suspendeu o desfoque da cápsula enquanto uma rota superior está ativa, além de expor rótulos e ações dos controles à árvore de acessibilidade. No roteiro completo comparado com a repetição de 0.6.0, o p95 de rasterização caiu 1,9%, o pico caiu 12,0% e o p95 do Animator subiu 1,8%. A captura final observou 173 amostras do Animator e 169 da rasterização. Os percentis descrevem uma passagem por versão e medem o tempo das etapas do motor Flutter.

### APK e atualização

- A compilação de distribuição ARM64 foi feita offline. O manifesto preserva `allowBackup=false`, as regras Android de extração e `USE_BIOMETRIC`. O APK SHA-256 é `F03E2C21494498CAF1E8318B427744B6C1D51A079698B0F2B94C438A065F4330`.
- O Android atualizou `br.com.nevkey` do código 7 para o 8 por `adb install -r`. O certificado, a data da primeira instalação e o identificador Android do aplicativo coincidiram antes e depois. O iniciador resolveu `br.com.nevkey/.MainActivity`. O app principal permaneceu fechado. A compilação de entrega também reabriu o campo persistido no cofre fictício, com o valor oculto e `FLAG_SECURE` ativo. Os pacotes de teste foram encerrados e desabilitados.

## Etapa 06 · 0.6.0-dev.1+7

### Linha de base e design

- Ponto de restauração `nevkey-pre-redesign` no commit `62245e9`. O teste `test/visual_evidence_test.dart` renderiza o mesmo percurso antes e depois a 390 × 844 dp com um cofre fictício em memória. Execute com `NEVKEY_VISUAL_EVIDENCE` apontando para a pasta de saída. A comparação local reúne 16 vistas, incluindo primeiro acesso, Cofre, filtros, formulários, diálogos, Gerador, Configurações e variações de tema.
- O desbloqueio passou de uma capa de largura total para um painel de marca e um formulário alinhados. O Cofre passou de cartões independentes para uma lista agrupada, manteve cartões compactos nos favoritos e oferece cadastro no estado vazio. O Gerador aproxima a senha de Copiar e Gerar e mantém ajustes em um painel separado.
- A revisão HIG considerou Materials e Motion (09/09/2025), Tab bars (08/06/2026), Accessibility (09/06/2025) e Modality (05/12/2023). As correções prioritárias foram leitura de identificadores e ações alcançáveis com texto ampliado e teclado. A cápsula e o scrim recebem os materiais suspensos, e os controles nativos foram preservados. `apple-design` orientou o feedback ao toque, a troca imediata do conteúdo, a continuidade do indicador e a opção de reduzir movimento. [Design system](DESIGN_SYSTEM.md)

### Verificações locais

- A formatação Dart e `flutter analyze --no-pub` passaram. A suíte com evidências aprovou 33 testes, incluindo contraste dos acentos, troca rápida de abas, prevenção de overflow do detalhe a 320 × 600 dp com teclado e fonte a 200%, navegação lateral a 1.100 dp e os quatro modos de aparência.
- O emulador Android 15 em modo avião abriu a compilação debug, configurou a senha mestra fictícia, cadastrou e reabriu uma conta, manteve a senha mascarada, percorreu os temas e o Gerador, bloqueou, desbloqueou e reencontrou o registro. A atualização sobre a instalação do emulador preservou a conta fictícia e a senha mestra. O backup cifrado de teste foi exportado e restaurado pelo seletor de arquivos do Android. TalkBack foi habilitado e seu serviço confirmou vínculo no emulador. A verificação auditiva em aparelho físico ficou pendente.
- O diff em relação à tag preserva o código nativo, os módulos de criptografia, sessão, persistência, codec, integração Android e geração de senhas. Os testes cobrem biometria simulada, bloqueio, gravação, backup v1 e v2 e restauração. As evidências usam exclusivamente dados fictícios, com a política de captura `FLAG_SECURE` em vigor.

### Desempenho

| Medição no emulador Android 15 | Resultado |
| --- | --- |
| Abertura a frio, debug x86_64, `am start -W` | 3.310, 3.502 e 4.476 ms, mediana de 3.502 ms |
| SurfaceView do app, 24 toques de navegação em debug, `SurfaceFlinger TimeStats` | 68 quadros, 0 descartes da camada, 0 aquisições atrasadas |
| Compositor global na mesma amostra | 69 quadros, 24 prazos perdidos, duração média de 13,072 ms |
| Abertura a frio da compilação ARM64, executada pela ponte nativa do emulador | 3.033 ms na primeira validação e 4.641 ms na reinstalação do APK final |

Os tempos incluem o ambiente do emulador e o custo de lançamento do Android. Os contadores do compositor global incluem o sistema inteiro. A comparação em Samsung usa as medições físicas abaixo.

### APK e instalação

- APK ARM64 compilado em modo offline com a assinatura local da versão 0.5.0-dev.1. Pacote `br.com.nevkey`, versão 7. O manifesto de release mantém `allowBackup=false`, regras de extração, `USE_BIOMETRIC` e ausência da permissão `INTERNET`. O APK final reabriu a conta fictícia após atualização no emulador e a janela ativa apresentou `FLAG_SECURE`. SHA-256 do APK `E754EF8940AB9FDF8156F0656EF1AC439D4B458ED3A825420500D1ED710BDFF6`.
- No Samsung SM-S947B, Android 17, o APK instalado da versão 6 e o candidato da versão 7 apresentaram o mesmo certificado SHA-256. O Android aceitou a atualização de `br.com.nevkey` com `adb install -r`. A data da primeira instalação e o identificador Android do aplicativo foram preservados. O app principal ficou disponível no iniciador e o cofre real ficou fechado durante toda a validação.

### Validação física em modo profile

Repetição no mesmo Samsung SM-S947B com a Etapa 04 (`6cf394a`, 0.4.0-dev.1+5) e o redesign (0.6.0-dev.1+7). Os dois APKs ARM64 em modo profile usaram o mesmo SDK e pacotes isolados com uma conta fictícia. Para a comparação principal, ambos rodaram em retrato a 1080 × 2340 px, densidade de 450 dpi, escala de fonte de 0,9 e escalas de animação Android de 1,0. O roteiro repetiu trocas entre abas, seletor de categorias, detalhe e abertura do formulário Instagram com o teclado. A abertura a frio usou `am start -W` após encerrar cada processo, com três execuções por versão.

| Medição | 0.4.0 repetida no Samsung | 0.6.0 no Samsung |
| --- | ---: | ---: |
| Abertura a frio, mediana de 3 | 249 ms | 246 ms |
| Abertura a frio, faixa observada | 249–267 ms | 246–259 ms |
| Desbloqueio até detectar o Cofre, uma amostra com UIAutomator | 2.998 ms | 2.740 ms |
| `Animator::BeginFrame`, amostras | 147 | 157 |
| `Animator::BeginFrame`, mediana / p95 / máximo | 2,32 / 3,97 / 11,13 ms | 2,11 / 3,58 / 15,22 ms |
| `GPURasterizer::Draw`, amostras | 143 | 151 |
| `GPURasterizer::Draw`, mediana / p95 / máximo | 2,71 / 10,00 / 19,58 ms | 1,93 / 9,43 / 18,96 ms |

As duas versões passaram pelas verificações de abas, filtro, detalhe e teclado. No redesign, o trilho lateral e a abertura e o fechamento do detalhe funcionaram também em paisagem. Durante o ensaio, a janela do perfil manteve `FLAG_SECURE`. A orientação original foi restaurada e os dois pacotes de teste foram encerrados e desabilitados ao terminar. O NevKey principal permaneceu habilitado no iniciador.

A abertura a frio ficou praticamente estável na repetição. O p95 do Animator caiu 9,9%, e o da rasterização caiu 5,7%. O pico isolado do Animator aumentou de 11,13 para 15,22 ms. O tempo até observar o cofre inclui a espera do UIAutomator.

A amostra histórica da Etapa 04 registrou 463 ms na abertura e 11,84 ms no p95 de rasterização, com um pico de 147,89 ms. Como a abertura medida para a mesma versão foi de 249 ms nesta repetição, a comparação principal acima usa as duas versões sob o roteiro e a configuração atuais do Samsung. Os percentis descrevem uma passagem de cada versão pelo roteiro.

## Etapa 05 · 0.5.0-dev.1+6

### Verificação no computador

- `flutter analyze --no-pub` passou sem apontamentos e `flutter test --no-pub` aprovou os 30 testes do projeto. O repositório não contém uma suíte `integration_test`.
- Foi verificado que o indicador retoma sua posição durante trocas rápidas. O teste do detalhe conferiu a centralização com e sem teclado, desfoque nos primeiros quadros, fechamento sincronizado, desfoque único sob a confirmação e dimensões iguais nas ações.
- As regressões cobrem primeiro acesso, ocultação da senha quando o foco muda, biometria automática e cancelamento em teste, bloqueio durante a entrada de um modal, favoritos, busca, cadastro, temas, movimento reduzido, texto ampliado e segurança do armazenamento. As imagens do Cofre, detalhe, Configurações e desbloqueio foram renderizadas no computador com registros fictícios.

### Instalação no Samsung

O pacote `br.com.nevkey`, código 6, foi compilado localmente e conferido com a chave de desenvolvimento da Etapa 04. O Android aceitou a atualização por `adb install -r`, preservando a instalação e a área de dados. Conforme solicitado, o aplicativo ficou fechado no Samsung e as verificações pararam na instalação. Banco, codec, Keystore, regras de bloqueio e proteção de captura permanecem com a implementação da versão anterior.

APK debug em `build/app/outputs/flutter-apk/app-debug.apk`. SHA-256 `BD2B4DCC17785DCADEC48E08D1F44BC736FE1DE0100EF3C02B948069E4B3DECD`. Ponto de restauração local `nevkey-pre-etapa-05` no commit `6cf394a`.

### Desempenho

A revisão de composição reduziu o sigma dos modais e da cápsula, removeu o desfoque dos avisos e evitou a camada de opacidade acima do filtro de fundo. O comparativo numérico com a Etapa 04 depende de nova medição no aparelho. Profile, TalkBack e testes funcionais no Samsung ficaram fora desta validação a pedido do usuário.

## Etapa 04 · 0.4.0-dev.1+5

### Análise, testes e APK

- `flutter analyze` passou sem problemas. `flutter test` aprovou 26 testes. Não há uma suíte `integration_test` no repositório. Os fluxos Android foram exercitados no Samsung por ADB e UIAutomator, apenas com contas e backups fictícios.
- A suíte cobre catálogo com 20 modelos, cadastro Instagram, mensageria, acesso corporativo e serviço personalizado, busca, favoritos, exclusão, geração segura, cópia, cancelamento da biometria, fechamento de modais, aviso persistente, temas, estilos, cores e movimento reduzido. Foi exercitado o layout com 320 dp e texto ampliado a 200%, além da navegação lateral em largura de 1.100 dp.
- Foram compilados APK debug para ARM64, APK profile da instalação isolada de teste e APK release local para inspeção. O pacote de distribuição tem `USE_BIOMETRIC`, `allowBackup=false` e as regras de extração Android, sem permissão `INTERNET`. Debug e profile mantêm a permissão da ferramenta Flutter para depuração.

A instalação principal `br.com.nevkey` passou do código 4 para o 5 com `adb install -r`. O Android aceitou a assinatura, preservou a data da primeira instalação e mostrou a nova versão em primeiro plano no Samsung. A verificação dos registros foi feita na instalação fictícia. O APK debug final tem SHA-256 `FB32B6AB365BF7A09C429D04F72967EE053B7B88EBB7EBA5EF38A72E871C2E1F`.

### Preservação, segurança e funcionamento offline

A instalação de validação começou com uma conta criada na Etapa 03. O Android aceitou `adb install -r`, preservou a data da primeira instalação e atualizou o código de versão 4 para 5. Com o Samsung em modo avião, o app reabriu o registro v1 com rótulo, usuário, e-mail e senha. O mesmo registro foi conferido após edição, gravação v2 e encerramento forçado. O app exportou um backup v2 pelo seletor nativo. Após o bloqueio no tempo configurado enquanto o seletor estava aberto, a restauração pôde ser retomada com a senha mestra. Os campos fictícios permaneceram íntegros após restaurar e reabrir o processo. A automação restaurou o estado anterior do modo avião.

A inspeção da instalação fictícia encontrou SQLite v2, cabeçalho e instantâneo em BLOB e ausência dos marcadores fictícios nos arquivos de banco, journal encontrado e amostra de logs. Os testes automatizados cobrem leitura de backup v1, restauração em outro cofre, compatibilidade do codec e falhas de senha, corrupção ou gravação. As imagens de evidência foram renderizadas por widgets com contas fictícias e segredo oculto. A proteção `FLAG_SECURE` foi conferida nos atributos da janela principal no Android.

### Medição no Samsung

A compilação profile final percorreu abas, filtros, detalhe, FAB e formulário Instagram. O Android registrou 463 ms na abertura a frio. A ação de desbloqueio até a observação do Cofre levou 3,08 s, incluindo a espera do UIAutomator.

| Medição Flutter | Eventos | p50 | p95 | Máximo |
| --- | ---: | ---: | ---: | ---: |
| `Animator::BeginFrame` | 232 | 0,74 ms | 3,10 ms | 15,02 ms |
| `GPURasterizer::Draw` | 206 | 3,61 ms | 11,84 ms | 147,89 ms |

O Android registrou 1 de 20 quadros atrasados na sua amostra da janela. Os eventos Flutter e Android têm amostras diferentes. O pico de rasterização ocorreu neste percurso automatizado e fica registrado como limitação. As medidas descrevem uma execução física específica.

Na instalação fictícia, o sensor forte do Samsung autorizou o envelope do Android Keystore, e a abertura seguinte, após encerramento forçado, autenticou pela biometria e mostrou o Cofre sem entrada de senha. Uma segunda abertura exibiu o pedido automático. A opção nativa **Usar senha mestra** encerrou o pedido sem reabri-lo, e a senha mestra desbloqueou o cofre fictício. A suíte também cobriu a tentativa manual e um novo pedido ao retornar ao app.

As imagens de validação mostram o Cofre, o detalhe, o formulário Instagram, a paleta clara e a tela de desbloqueio. O ponto de restauração local é `nevkey-pre-etapa-04`, que aponta para o commit `1f10970`.

A revisão independente de segurança segue pendente.

## Histórico · Etapa 03

A versão do projeto é `0.3.0-dev.1+4`. A aplicação principal usa `br.com.nevkey`. As instalações de validação usam os sufixos `.validation` e `.restore`. O nome público do pacote e o banco de dados da instalação principal permanecem independentes das amostras.

## Evidências no Samsung

Em uma instalação isolada, as operações de criação, cadastro, encerramento forçado, desbloqueio e bloqueio manual foram exercitadas em modo avião. O cofre nasceu vazio. Foi possível reabrir a conta fictícia e conferir usuário, e-mail e senha. O estado anterior do modo avião foi restaurado ao encerrar a verificação.

O relógio da automação mediu 3,79 s da ação de criar até a tela observável e 3,17–3,41 s da ação de desbloquear até a tela. Esses intervalos incluem animação, processamento da senha e custo de observação do UIAutomator. São medidas de experiência em APK debug no aparelho, não de microbenchmark isolado do Argon2id.

Uma leitura via `run-as` restrita à instalação debug de teste encontrou SQLite v2 e colunas BLOB para cabeçalho e instantâneo. Os marcadores fictícios estavam ausentes do arquivo bruto, dos journals encontrados e da amostra de logs do processo examinada.

O backup foi exportado pelo seletor Android em modo avião. O arquivo de teste continha o envelope autenticado e não apresentou os marcadores em claro. Uma segunda instalação, com senha mestra própria, migrou uma base de teste v1 para v2, restaurou o arquivo e reabriu a mesma conta depois de encerramento forçado, ainda em modo avião.

A instalação principal do APK debug foi aberta até a tela de primeiro acesso. Nenhum registro foi criado nesse pacote. O Android registrou uma primeira instalação para esse pacote no Samsung, e não havia preferências anteriores disponíveis para uma comparação. Não foi executada desinstalação ou limpeza de dados. A captura do conteúdo da janela pelo ADB foi bloqueada no aparelho.

## Automação de regressão

Os 20 testes aprovados cobrem a criação do cofre, cifragem autenticada, rejeição de adulteração e de troca de instantâneos entre cofres, senha incorreta, limitação de tentativas, gravação e interrupção de sessão, troca de senha atômica, backup e restauração em outro cofre, falhas de escrita, biometria simulada, filtros, gerador, interface e acessibilidade. Os testes de busca com 100, 500 e 1.000 contas executaram em laboratório no computador. A média observada em uma execução foi aproximadamente 1,35 ms, 1,66 ms e 2,75 ms por busca respectivamente. Os números são amostras dessa execução.

## Reinicialização e atualização em emulador

No Pixel 6a emulado, a conta fictícia foi reaberta após reinicialização completa do Android. Em seguida, a instalação isolada foi atualizada com preservação de dados, do código interno 4 para o 5. Usuário, e-mail e senha da conta permaneceram íntegros. Essa verificação de atualização e reinicialização não se confunde com o encerramento forçado confirmado no Samsung.

## Configuração de distribuição

A inspeção do manifesto mesclado no APK release encontrou `USE_BIOMETRIC` e a permissão interna de receiver criada pelas bibliotecas Android. O manifesto não solicita `INTERNET`, define `allowBackup=false` e incorpora as regras para extração e backup. O artefato release foi gerado localmente para inspeção. A entrega de instalação usa o APK debug.

## Confirmações manuais no Samsung

1. Para testar o sensor físico, use uma instalação de teste e cadastre uma conta fictícia. Abra **Configurações → Segurança do cofre → Configurar biometria**. Autorize no diálogo Android com um sensor forte cadastrado. Bloqueie o cofre, toque em **Desbloquear com biometria** e autentique. Repita escolhendo **Usar senha mestra** no diálogo nativo. Depois, desative a biometria e confirme que a entrada pela senha mestra continua funcionando.
2. Para repetir a persistência após reiniciar o Samsung, primeiro confira que o registro fictício foi salvo na instalação de teste. Reinicie pelo menu do Android. Desbloqueie o telefone, abra a mesma instalação, informe a senha mestra e verifique usuário, e-mail e senha do registro. Esse procedimento não exige desinstalação nem limpeza de dados.

As verificações de desenvolvimento complementam a revisão interna. Uma auditoria independente ainda é necessária antes de guardar credenciais reais.

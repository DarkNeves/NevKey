# Validação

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

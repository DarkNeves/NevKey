# Validação da Etapa 03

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

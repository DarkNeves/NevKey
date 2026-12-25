# Backup e recuperação do cofre

## Criar e conservar uma cópia

1. Em **Configurações → Segurança do cofre**, selecione **Exportar backup**.
2. Defina a senha do backup. Guarde-a em local separado do arquivo.
3. No seletor de documentos do Android, salve o arquivo `.nevkey` com um nome novo. Escolha uma pasta local para uso offline. Mantenha a cópia anterior até verificar a nova.
4. Verifique a recuperação em uma instalação vazia e isolada usando uma cópia do arquivo. Confirme as contas, campos e categorias após reabrir o cofre de teste.

## Restaurar sem perder a base anterior

1. Faça um backup da instalação de destino se houver dados a preservar.
2. Em **Segurança do cofre**, selecione **Restaurar backup** e escolha uma cópia do arquivo.
3. Informe a senha do backup. Se a política de bloqueio atuar ao abrir o seletor, desbloqueie o cofre e retome a importação oferecida pelo app.
4. Revise a quantidade de contas e confirme somente se quiser substituir a base atual. A restauração substitui todo o instantâneo. As alterações entram em uma transação no SQLite, depois da validação do arquivo e da confirmação.

O envelope v1 autentica formato, finalidade e parâmetros. Os codecs de contas v1 a v6 são aceitos, com gravação na menor versão capaz de guardar todos os campos. Um arquivo usando recursos recentes pode exigir leitor mais novo. O arquivo pode ser restaurado em uma instalação compatível com senha mestra e certificado Android diferentes. O laboratório verificou esse cenário com cinco contas fictícias, duas categorias e payload v6. A cópia portátil usa a senha do backup e contém o conteúdo cifrado do cofre. A instalação de destino mantém sua identidade Android e configura sua própria senha mestra, biometria e preferências locais. A política de assinatura do Android continua aplicável às atualizações da instalação existente. [Resultado do ensaio](SECURITY-AUDIT.md#portabilidade-entre-certificados-android) O app valida até 17 MiB no arquivo, 12 MiB de conteúdo em claro e 10 mil contas. [Segurança](SECURITY.md)

Senha incorreta, conteúdo inválido e cancelamento antes da confirmação preservam o cofre em uso. Uma interrupção durante a escrita pode deixar o destino da exportação incompleto, conforme o provedor. Guarde pelo menos uma cópia verificável. As operações de falha de escrita e compatibilidade são cobertas pelos testes listados na [validação](VALIDATION.md).

## Perda da senha ou falha de armazenamento

A recuperação depende de um backup utilizável e da senha correspondente. A biometria depende do vínculo ativo no aparelho, pode ser invalidada e não recupera a senha mestra. Se o app ainda desbloquear, exporte uma cópia enquanto for possível. Em caso de falha de leitura da base, preserve os arquivos e a instalação. Use uma instalação vazia e uma cópia de backup validada para recuperar os registros.

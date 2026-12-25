# Aviso de Privacidade

Versão dos documentos 1.0. Texto proposto para uso privado, sujeito a revisão jurídica antes de distribuição pública.

## Cofre local

As credenciais e os dados das contas são armazenados de forma criptografada na área privada do app. O cadastro, a busca, o gerador e as demais funções essenciais do cofre funcionam offline. Não há conta online obrigatória. A revisão da implementação e das dependências não identificou publicidade, telemetria ou relatórios remotos no NevKey.

## Aparelho, biometria e preferências

O banco privado contém os dados do cofre e os registros necessários à autenticação. Quando a biometria é configurada, o Android Keystore protege o material necessário ao desbloqueio. O Android gerencia as digitais e a imagem facial. O NevKey recebe o resultado da autenticação e pode executar a operação autorizada pelo sistema.

As preferências locais guardam aparência, organização, opções de segurança e consulta de logotipos. A escolha do ícone é mantida pelo Android. O aceite dos termos guarda a versão e a data no aparelho. Se você adiar o aviso, o app registra a versão apresentada para evitar repetir a solicitação. Esses registros ficam no aparelho.

## Sessão e área de transferência

Durante uma sessão desbloqueada, a busca e outras operações usam os dados em memória. O bloqueio fecha a sessão, descarta revelações e fecha conteúdo protegido. Cópias geridas pelo runtime podem permanecer até a coleta. Ao pedir uma cópia, você envia o conteúdo escolhido para a área de transferência do Android. O app marca a cópia como sensível e tenta removê-la no prazo configurado se reconhecer que ela ainda é sua. O teclado, o app em foco e outros serviços autorizados podem ter acesso conforme a versão e as permissões do sistema. Em versões anteriores à API 29, o acesso por outros apps pode ser mais amplo.

A janela do cofre usa proteção contra capturas. Nas versões compatíveis, o NevKey também desativa a miniatura da tela de recentes. Rótulos e conteúdo visível podem ser lidos pelos serviços de acessibilidade que você habilitar. Essas proteções dependem da integridade do aparelho.

## Exportação e restauração

A exportação cria um arquivo de backup criptografado no destino que você selecionar. O provedor escolhido recebe o arquivo, seu nome e metadados e pode armazená-lo ou sincronizá-lo conforme suas configurações. Para manter a exportação no aparelho, escolha um destino local. Mantenha cópias verificadas em locais seguros. Perder o aparelho, desinstalar o app ou limpar seus dados pode apagar o cofre. Não há restauração remota da senha mestra.

## Consulta opcional de logotipos e favicons

A consulta vem desligada e pode ser alterada nas configurações. Quando habilitada, o editor pode pesquisar o domínio público selecionado no catálogo ou informado e confirmado. O resolvedor DNS recebe o domínio público. O servidor do serviço recebe uma conexão HTTPS e o caminho usado para localizar ou buscar o ícone na mesma origem. O resolvedor ou o servidor podem observar endereço IP de origem ou da rede intermediária, horário, dados da conexão e cabeçalhos padrão do cliente, conforme o ambiente de rede.

A consulta do NevKey não envia nome de usuário, e-mail, senha, anotações ou campos personalizados. A busca do cofre, caminhos privados e parâmetros de URLs informadas também ficam fora da consulta. O adaptador restringe destinos, portas, redirecionamentos, conteúdo e tamanho e mantém a verificação TLS. Os símbolos do catálogo, as imagens importadas e os ícones salvos no cofre continuam disponíveis offline. Aceitar os termos não ativa essa consulta.

## Links e controles

Somente uma ação explícita abre links institucionais no navegador. O navegador, as extensões, o resolvedor DNS, os serviços de acessibilidade e o provedor de arquivos têm controles e regras próprios. Você pode desativar a consulta de logotipos sem perder acesso aos seus dados e pode reler este aviso em Sobre o NevKey.

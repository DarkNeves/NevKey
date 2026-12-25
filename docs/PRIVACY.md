# Aviso de Privacidade

Versão dos documentos 1.2 · Revisão da edição 1.2.0.

## O cofre funciona no seu aparelho

O NevKey é gratuito e seu código é aberto. Para criar, desbloquear, pesquisar ou organizar o cofre, você usa o próprio aparelho e pode ficar offline. Você pode usar o cofre sem criar conta online. O aplicativo guarda os dados em um banco criptografado na área privada do Android.

O cofre pode conter nomes de contas, usuários, e-mails, senhas, sites, CPF, telefones, notas, categorias, campos personalizados e imagens que você escolher guardar. O app usa esses dados para mostrar, organizar e pesquisar suas contas no aparelho. Durante o desbloqueio, os dados necessários à sessão são usados em memória.


Os serviços personalizados, seus logotipos e a estrutura dos campos são guardados no cofre cifrado e integram seu backup. Ao reutilizar um serviço salvo, o NevKey usa o catálogo do aparelho. O modelo não inclui valores de credenciais.

## O que chega ao desenvolvedor

Nesta edição, o NevKey não envia o conteúdo do cofre a Israel Moreno, desenvolvedor do aplicativo. O projeto não mantém servidor para receber credenciais e o código e as dependências empacotadas não incluem anúncios, rastreadores, telemetria ou envio automático de falhas ao desenvolvedor. Se você enviar uma mensagem de suporte, Israel Moreno poderá receber o endereço de contato e o conteúdo enviado para responder à solicitação e cumprir obrigações aplicáveis. Envie apenas as informações necessárias. Evite anexar senhas, backups, documentos pessoais ou imagens de um cofre real.

## Consulta opcional de logotipos

A busca pela internet vem desligada. Você pode ativá-la e desativá-la em Configurações, na seção Cofre e serviços. Quando ativada, o editor pode consultar automaticamente um domínio que ele identificou no catálogo ou que você indicou e confirmou ao sair do campo de site. A opção manual mostra uma confirmação do domínio. Use apenas o domínio público oficial do serviço, sem identificadores pessoais. Aceitar os Termos de Uso não liga esse recurso.

Numa consulta, o resolvedor DNS da sua rede recebe o domínio. O site consultado recebe pedidos HTTPS na mesma origem para localizar o ícone. Dependendo do caminho, os pedidos podem incluir a página inicial ou o arquivo que o site usa para indicar o ícone. O resolvedor, o site e a infraestrutura de rede podem registrar dados como o domínio, o IP, o horário, os cabeçalhos técnicos e o caminho do recurso, conforme seu papel. Esses serviços são escolhidos pela configuração da rede ou pelo domínio consultado e podem operar fora do Brasil. A consulta automática é direcionada apenas ao domínio do serviço.

A consulta não lê nem envia os valores de senha, CPF, e-mail, usuário, notas ou campos personalizados guardados no cofre. O app usa o domínio, sem incluir o caminho, os parâmetros ou o fragmento do endereço que você digitou. O domínio deve ser público. Desativar a consulta interrompe novas buscas do app. Os ícones do catálogo, as imagens já salvas e as funções do cofre continuam disponíveis offline. Desativar a opção não apaga registros que outro serviço já tenha feito.

## Pesquisa manual com fontes alternativas

Se você confirmar uma pesquisa manual, o NevKey também consulta a API do Wikimedia Commons e pode baixar prévias no servidor de imagens da Wikimedia. A consulta envia o nome público do serviço reconhecido no catálogo ou o domínio público confirmado e o termo usado para localizar logotipos. A Wikimedia recebe os metadados da conexão, como IP, data e cabeçalhos técnicos, e aplica sua própria política de privacidade, disponível em https://foundation.wikimedia.org/wiki/Policy:Privacy_policy.

A consulta alternativa não recebe conteúdo dos campos do cofre. As prévias aprovadas são validadas antes de aparecer. A origem e a indicação de licença ficam visíveis na escolha. A imagem que você salvar fica no payload criptografado e pode ser usada offline. Você pode cancelar a busca ou importar uma imagem da galeria. O NevKey preserva uma imagem personalizada até que você escolha outra.

## Biometria e preferências do Android

Se você ativar a biometria, o Android verifica sua impressão digital ou o método forte compatível configurado no aparelho. O NevKey usa a autorização do sistema e uma chave protegida pelo Android Keystore para desbloquear o cofre. O aplicativo não recebe a imagem do rosto nem da impressão digital.

O aparelho guarda preferências de aparência, organização, bloqueio, área de transferência e busca de logotipos. O Android guarda o ícone escolhido para o lançador. O NevKey registra localmente a versão e a data do aceite dos termos ou a versão do aviso que você adiou.

## Backup, restauração e exclusão

Quando você exporta um backup, o NevKey cifra o arquivo com a senha definida para essa cópia. O destino que você escolher recebe o arquivo, seu nome e metadados. Um provedor de documentos pode guardar ou sincronizar a cópia conforme suas configurações. Para manter o arquivo no aparelho, escolha um destino local. A restauração depende de um arquivo compatível e da senha do backup. Ela substitui o conteúdo atual do cofre após sua confirmação.

Você pode excluir contas pelo cofre. Para apagar o cofre e as preferências desta instalação, limpe os dados do NevKey nas configurações do Android. Backups, arquivos guardados em outros apps e cópias já sincronizadas precisam ser excluídos separadamente no destino correspondente. O NevKey não oferece exclusão remota, nem garante que a exclusão no aplicativo apague cópias feitas pelo aparelho ou por terceiros.

## Limites das proteções

Ao copiar um valor, você o envia para a área de transferência do Android. O NevKey marca a cópia como sensível e, se houver um prazo configurado, tenta removê-la quando consegue reconhecer a própria cópia e tem acesso à área de transferência. Versões antigas do Android podem permitir acesso mais amplo. Teclados, serviços de acessibilidade autorizados e o app em foco também dependem das permissões e do comportamento do sistema.

O NevKey protege a janela contra capturas e, nas versões compatíveis, oculta a miniatura nos recentes. Ao bloquear, o app encerra a sessão e oculta o conteúdo protegido. Parte do conteúdo processado pode permanecer em memória até o sistema reutilizá-la. A proteção depende também da integridade do aparelho e da senha escolhida.

## Direitos e contato

Para tratar de privacidade ou exercer direitos relativos a dados que você tenha enviado ao projeto, escreva para Israel Moreno pelo endereço de contato exibido no perfil GitHub DarkNeves. O perfil está em https://github.com/DarkNeves. Prefira uma mensagem privada. O desenvolvedor não consegue abrir, editar, exportar ou excluir o conteúdo do seu cofre à distância. Se o pedido envolver registros de um provedor de DNS, de um site consultado ou de um serviço de arquivos, utilize também o canal do serviço responsável.

Conforme o caso, a LGPD permite pedir confirmação do tratamento, acesso, correção, informação sobre compartilhamento, portabilidade e anonimização, bloqueio ou eliminação de dados tratados de forma irregular ou excessiva. Você também pode se opor a tratamento irregular e, quando for o caso, revogar o consentimento e pedir a eliminação de dados tratados com base nele, observadas as hipóteses legais de conservação. Você pode procurar a ANPD pelos canais oficiais se o pedido não for atendido.

## Links e consulta deste aviso

Links institucionais abrem o navegador somente ao seu comando. O navegador e os sites acessados aplicam suas próprias regras. Você pode ler este aviso a qualquer momento em Configurações, em Sobre o NevKey.

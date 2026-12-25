# Subsídios para revisão jurídica

Os [Termos de Uso](TERMS.md) e o [Aviso de Privacidade](PRIVACY.md) atuais passaram por conferência técnica com o aplicativo. São propostas para revisão profissional antes da distribuição pública. Esta revisão registra o que o código faz e os pontos de decisão para o parecer.

| Tema | Comportamento conferido |
| --- | --- |
| Conta e cofre | O cofre usa armazenamento privado e cifrado no Android. As funções essenciais operam offline, sem cadastro online obrigatório. |
| Publicidade e telemetria | A inspeção da implementação e das dependências desta versão não identificou publicidade, telemetria nem relatórios remotos. |
| Favicons | A consulta vem desligada e depende de um domínio público do catálogo ou indicado e confirmado pelo usuário. A solicitação usa DNS e HTTPS. O destino pode observar domínio, caminho público do ícone, IP, cabeçalhos e metadados de rede. Usuários, senhas, notas e campos personalizados ficam fora da solicitação. |
| Backup e recuperação | O usuário seleciona o destino de um arquivo autenticado e cifrado por senha própria. O provedor Android escolhido pode armazenar ou sincronizar esse arquivo. A senha mestra não tem recuperação remota. |
| Proteção e limites | O sistema controla biometria e parte das permissões de captura. Teclados, acessibilidade e clipboard ficam sujeitos ao Android. Proteger a senha mestra e a senha do backup é parte da operação do cofre. |
| Ciência e aceite | Data e versão do aceite ficam apenas nas preferências locais. Adiar o aviso em uma instalação existente preserva o acesso e a exportação. O aceite não habilita a consulta externa. |
| Código e marcas | MIT se aplica ao código original. Ativos de terceiros conservam suas licenças, avisos e direitos de marca. |

O parecer deve tratar a identificação e o contato adequados do responsável pela distribuição, o enquadramento e a transparência do fluxo opcional de favicons, os direitos aplicáveis do usuário, a retenção sob controle do aparelho e dos provedores escolhidos e a redação para distribuição pública. A versão pública usa símbolos Lucide, sem distribuir os logotipos de terceiros que integravam o catálogo privado. O parecer deve revisar o uso nominativo de serviços, o fluxo opcional de favicons e os materiais promocionais atualizados. [ANPD](https://www.gov.br/anpd/pt-br/acesso-a-informacao/perguntas-frequentes)

# Segurança

## Modelo de ameaças

O cofre protege contra leitura casual do armazenamento do app, exposição de cópias de arquivos e adulterações detectáveis do conteúdo. Os componentes do Android e o processo do aplicativo integram a base de confiança. Um aparelho com root, instrumentação, teclado comprometido, serviço de acessibilidade malicioso ou captura externa da tela pode observar conteúdo durante o uso. O APK debug é para validação e tem superfície de depuração ampliada.

## Identidade e informações institucionais

As três entradas do launcher apontam para a mesma atividade protegida. O canal institucional consulta versão, alterna somente esses componentes e abre links HTTPS de repositórios GitHub mediante ação explícita. A consulta de logotipos permanece a única comunicação opcional feita pelo próprio NevKey.

O catálogo personalizado integra o registro cifrado do cofre. Seu modelo guarda nomes de campos, regras e preferências, sem valores de credenciais. As imagens são deduplicadas no mesmo limite do cofre, ficam na memória durante a sessão e viajam somente no backup cifrado. A gestão e a reutilização de serviços salvos não iniciam consultas externas.

O aceite e o adiamento são preferências locais. O aceite guarda somente versão e data UTC. O aviso em uma instalação existente é apresentado após desbloquear e permite adiar com acesso ao cofre e à exportação. A aceitação fica independente da consulta opcional de logotipos. [Aviso de Privacidade](PRIVACY.md)

## Criptografia e chaves

- `cryptography` 2.9.0 fornece AES-256-GCM e Argon2id. A implementação criptográfica roda em isolates. O perfil v1 usa 65.536 KiB de memória, três passes e uma lane. A criação exige uma senha mestra de pelo menos 12 caracteres. A limitação progressiva de tentativas protege a interface durante o processo atual. Um atacante com acesso ao arquivo está sujeito à derivação, não ao temporizador da interface.
- A chave do cofre tem 32 bytes aleatórios. A senha mestra deriva uma chave de 32 bytes com um salt aleatório de 16 bytes. A derivação protege apenas o envelope da chave. A troca da senha verifica a senha atual, gera novo salt e substitui atomicamente o envelope no SQLite.
- Cada cifragem usa nonce aleatório de 12 bytes e tag GCM de 16 bytes. Cabeçalhos de senha e backup autenticam formato, finalidade, identificador e parâmetros de derivação como AAD. O instantâneo autentica sua versão e o identificador do cofre e inclui os metadados de todas as contas. Um instantâneo de outro cofre é rejeitado. Um instantâneo antigo válido do mesmo cofre pode ser reapresentado por um atacante que controle o armazenamento. Não há contador externo resistente a rollback.
- Android 11 ou posterior pode proteger uma cópia da chave no Android Keystore com AES-GCM e autenticação forte a cada operação. O diálogo nativo entrega o `Cipher` autorizado associado ao `CryptoObject`. Impressão digital ou face são elegíveis quando o Android as classifica como `BIOMETRIC_STRONG`. O vínculo é invalidado por mudanças de cadastro biométrico conforme o Keystore. A senha mestra é o caminho de retorno.
- Buffers de chave e conteúdo descriptografado são limpos quando controlados pelo app. Strings em Dart, buffers do runtime e cópias intermediárias podem permanecer em memória até serem coletadas. Flutter e Dart não oferecem apagamento determinístico de toda cópia.

Quando habilitada e disponível, a biometria Android pode iniciar automaticamente uma vez por entrada com o cofre bloqueado. Cancelar ou perder foco para o próprio diálogo mantém o desbloqueio por senha mestra e a tentativa manual. A chave só pode ser recuperada pelo fluxo existente do Android Keystore após autenticação forte.

## Backup e recuperação

O arquivo `.nevkey` v1 contém um cabeçalho com parâmetros e um único BLOB autenticado. Todo o conteúdo das contas está cifrado com uma chave derivada de uma senha de backup própria. Base64 serve para transporte do envelope. O backup é portátil para outra instalação e independe do Keystore e da senha mestra originais.

O app usa o seletor de documentos Android e só aceita URIs de documentos verificadas pelo sistema. A E/S do provedor tem fila separada do SQLite do cofre. Escolha uma pasta local para trabalhar offline. O leitor aceita até 17 MiB de arquivo, 12 MiB de conteúdo em claro e 10 mil contas. Ele rejeita perfis desconhecidos antes de derivar, verifica a tag do envelope e valida todas as contas antes de solicitar confirmação. Apenas a confirmação dispara a transação de restauração. Se o seletor acionar o bloqueio imediato, o app pode manter o arquivo ainda cifrado em memória para retomar a restauração após desbloquear.

Guarde um backup recuperável e a senha dele. A perda da senha mestra, a limpeza dos dados, a desinstalação ou a perda do aparelho pode impedir o acesso. Se a base falhar, preserve os arquivos existentes. Em outra instalação, crie um cofre vazio e restaure uma cópia válida pelo seletor. Uma auditoria e um processo de recuperação supervisionado são recomendados para falhas de armazenamento.

Os modelos de serviço guardam telefones, CPF, identificadores e campos confidenciais dentro do payload cifrado. O codec lê v1 a v6 e grava a menor versão compatível com os dados. O v5 armazena cores de cartão e IDs Lucide escolhidos, sem expandir as permissões de rede ou o esquema SQLite. O v6 inclui até 128 categorias personalizadas, seus nomes, ícones e cores, além dos vínculos de conta e das tintas independentes. Esses metadados integram o mesmo instantâneo cifrado e os backups cifrados. O leitor valida unicidade, cores e integridade referencial antes de restaurar. Backups antigos continuam legíveis. Backups com novos metadados v6 exigem um leitor v6. A versão do envelope de backup permanece independente da versão do payload.

Nomes, valores e o indicador de confidencialidade dos campos personalizados são gravados no mesmo conteúdo autenticado das contas e incluídos nos backups cifrados. Cada conta admite até 64 campos, com nomes de até 128 unidades UTF-16 e valores de até 4.096. Campos novos começam confidenciais e aparecem no bloco principal do editor. A lista do cofre e o índice de busca excluem nomes e valores desses campos. As credenciais vizinhas aparecem durante o carrossel da sessão desbloqueada. Os valores confidenciais seguem a ocultação normal e apenas a credencial central assentada recebe foco, ações e semântica. O detalhe exige revelação explícita, a cópia usa o adaptador de clipboard sensível e o bloqueio descarta a interface e o estado de revelação. Os formulários desabilitam sugestões e aprendizado do teclado para campos personalizados.

## Privacidade Android

O app usa `FLAG_SECURE` e desabilita as capturas da visão de recentes nas versões compatíveis. Marca cópias como sensíveis e tenta removê-las no prazo escolhido se um marcador confirmar que o conteúdo ainda é do NevKey. Quando o Android bloqueia leitura da área de transferência em segundo plano, a tentativa é retomada ao obter foco. Encerrar o processo, a política do aparelho ou um gerenciador de clipboard podem impedir a limpeza. No editor de contas, copiar ou recortar campos selecionáveis pelo menu ou por atalho usa o mesmo adaptador nativo da cópia no detalhe. Campo confidencial continua com seleção restrita. Consulte o [modelo de ameaças](THREAT-MODEL.md) e os limites de [privacidade](PRIVACY.md).

As contas ficam fora de SharedPreferences e de índices persistentes de pesquisa. A base e os arquivos privados são excluídos do backup em nuvem e da transferência do Android. O manifesto principal pede biometria, e debug/profile incluem a permissão do serviço de desenvolvimento. Desde a Etapa 08, `INTERNET` permite a consulta opcional de logotipos. O manifesto rejeita tráfego em texto claro.

A listagem mantém senha e PIN fora da renderização. O detalhe inicia com os segredos ocultos. O fechamento normal mantém a geometria dos cartões, retira as revelações e desativa toque, foco e semântica durante a saída. O bloqueio encerra a rota imediatamente. A troca de rota de sessão remove os modais e o estado de revelação. Avisos internos usam mensagens genéricas. O Android continua protegendo a janela com `FLAG_SECURE`.

Os campos da senha mestra iniciam ocultos. A ação de visibilidade é local ao campo. O campo volta a ficar oculto quando perde o foco ou é desativado, com seleção de texto desativada enquanto a senha está visível. As transições dos modais pertencem à sessão e são removidas no bloqueio.

## Logotipos e domínios de serviços

A paleta de imagem personalizada ou baixada é derivada localmente de uma amostra de até 24 × 24 pixels. O carrossel mantém uma janela curta de resultados em memória e descarta seus recursos de decodificação ao concluir a amostragem. A composição das credenciais permanece em memória na sessão desbloqueada. Paletas e representações visuais ficam fora dos arquivos, registros técnicos e solicitações de rede.

- A identificação offline usa somente metadados de marca empacotados, o nome, o identificador do serviço e o domínio público informado. Correspondências aproximadas e sugestões são calculadas em memória. Somente domínios confirmados ou correspondências exatas do catálogo continuam elegíveis para a consulta autorizada. O carrossel conserva os detalhes vizinhos em uma janela de até cinco cartões. As revelações são limpas no início do deslocamento e ao bloquear. O aplicativo libera a janela ao fechar a rota ou encerrar a sessão.
- O payload autenticado v4 guarda o domínio, a escolha da marca e o PNG, com deduplicação por conteúdo. Os índices existem no próprio instantâneo cifrado. Não são produzidos nomes de arquivo por conta, índices em preferências ou registros de consulta. Uma gravação posterior exclui imagens sem referência do novo instantâneo. Backups anteriores continuam legíveis pela versão atual. Backups que já contêm payload v4 precisam desta versão ou posterior.
- O seletor Android fornece um URI temporário por intenção nativa. O app aceita imagem estática compatível, limita o arquivo de entrada a 6 MiB e a resolução de origem a 24 megapixels, e reencoda em PNG de até 128 px por lado, sem metadados do arquivo original. O leitor Dart valida assinatura, dimensões, formato dos blocos, CRC e tamanho dos dados de imagem descomprimidos. A imagem só chega ao banco após a confirmação e o salvamento. Se o Android bloquear o cofre durante a seleção, o editor e o resultado pendente são descartados.
- O adaptador recebe somente o domínio público confirmado ou pré-definido para o serviço. Conecta apenas por HTTPS na porta 443 ao IP público validado e verifica a cadeia TLS e o nome original. Veda redirecionamentos entre origens, proxy, parâmetros oriundos da URL informada e fragmentos. Limita tempo, respostas e imagens e normaliza os formatos raster aceitos em PNG estático. Respostas SVG externas, scripts e referências remotas ficam fora do formato aceito. Os SVGs locais entram no catálogo após revisão de origem e estrutura. A busca manual e confirmada pode consultar a API do Wikimedia Commons pelo nome público do catálogo ou domínio público, usando os hosts e caminhos predefinidos. As prévias são limitadas a mídia raster com metadados de domínio público ou CC0. A escolha grava a imagem na conta cifrada. O teto do conjunto de imagens em um instantâneo é de 2 MiB.
- A consulta vem desativada e ocorre somente no editor após ativação nas preferências. O transportador recebe o domínio público e caminhos de ícone da mesma origem. A aplicação cancela solicitações obsoletas e descarta resultados após o encerramento da sessão. Telemetria, sincronização e consultas em massa permanecem ausentes. O cache nunca recebe senhas, usuários, e-mails ou valores de campos como argumentos de consulta. [Arquitetura](ARCHITECTURE.md#consulta-externa-opcional)

## Assinatura do aplicativo

Builds release exigem o keystore exclusivo do NevKey e verificam o SHA-256 do certificado público antes do empacotamento. A chave definitiva é independente da senha mestra, das chaves do cofre e das credenciais do Android Keystore. A [documentação de assinatura](SIGNING.md) descreve a custódia e a migração da instalação assinada com o certificado anterior.

## Revisão técnica

Consulte a [auditoria de preparação da primeira versão estável](SECURITY-AUDIT.md), o [inventário de dependências](SBOM.cdx.json) e o [procedimento de backup e recuperação](BACKUP-RECOVERY.md).

| Referência | Verificação e limites |
| --- | --- |
| MASVS-STORAGE e MASTG | SQLite privado, conteúdo cifrado e busca apenas em sessão. Inspeção amostral de banco, journal quando presente e logs com dados fictícios. A proteção depende do isolamento Android. |
| MASVS-CRYPTO | Primitivas mantidas em biblioteca, nonce/salt aleatórios, AAD e testes de adulteração e senha incorreta. Cabe uma revisão independente do protocolo e dos parâmetros no conjunto de aparelhos suportados. |
| MASVS-AUTH | Senha mestra, limitação de interface, bloqueio de sessão e chave Android por uso biométrico. O caminho de sucesso da biometria física requer confirmação do proprietário. |
| MASVS-PLATFORM e PRIVACY | Seletor oficial, captura protegida, cópia sensível, exclusão de backup automático e regras de acesso Android. Permanecem limites para dispositivos comprometidos e extensões invasivas. |
| MASVS-CODE | SDK e dependências fixados no lockfile, análise estática e testes. Consulta OSV aos três pacotes destacados abaixo. Desempenho e correção dos limites de migração devem ser reavaliados quando o esquema evoluir. |

Cryptography 2.9.0 usa Apache-2.0. A consulta OSV de 06/12/2026 retornou zero avisos para `cryptography 2.9.0`, `typed_data 1.4.0` e `shared_preferences_android 2.4.28`. O SQLite e o Keystore são APIs da plataforma. A versão do backend de preferências foi preservada por compatibilidade com o APK Android validado. A consulta cobre os pacotes indicados e complementa a revisão de dependências. Ela não substitui uma auditoria.

[OWASP MASVS](https://mas.owasp.org/MASVS/) · [OWASP MASTG](https://mas.owasp.org/MASTG/) · [RFC 9106](https://www.rfc-editor.org/rfc/rfc9106.html) · [Biometria Android](https://developer.android.com/identity/sign-in/biometric-auth) · [SQLite Atomic Commit](https://www.sqlite.org/atomiccommit.html)

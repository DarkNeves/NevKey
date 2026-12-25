# Modelo de ameaças

## Ativos e fronteiras de confiança

- Cofre e backups contêm credenciais e dados pessoais. Senha mestra, chave da sessão e resolução de biometria protegem o acesso. A assinatura Android identifica as atualizações autorizadas.
- Flutter, Dart, Android, Keystore, armazenamento, entrada e bibliotecas empacotadas integram a base de confiança. O editor cruza fronteiras controladas ao copiar, escolher arquivo ou consultar voluntariamente uma marca. Esses destinos têm políticas próprias.
- O app recebe o ciphertext de um backup e só altera o cofre após autenticar, decodificar e confirmar toda a importação. O leitor do SQLite mantém o esquema existente e a base privada. A atualização deve manter identificador e assinatura compatíveis.

| Cenário | Controles | Risco residual |
| --- | --- | --- |
| Aparelho bloqueado, perdido ou arquivo copiado | Android sandbox, chave aleatória e envelopes autenticados, derivação por Argon2id, bloqueio de sessão. | A segurança depende também da senha escolhida e do sistema. Um instantâneo anterior válido do mesmo cofre pode ser aceito sob controle do armazenamento. |
| Adulteração de registros ou backup | Autenticação dos envelopes, vínculo ao cofre e validação do formato antes de substituir. | A integridade não evita indisponibilidade por dano ou exclusão e não garante recuperar uma base sem backup. |
| Abuso de autenticação visual | Sessão central controla rotas, resultados assíncronos e chave. Biometria forte exige operação autorizada no Keystore. | O limitador de tentativas da interface reside no processo. Validação do hardware e da política do Android depende do aparelho. |
| Observação de conteúdo desbloqueado | Dados secretos ocultos por padrão, semântica e interação limitadas ao cartão ativo, janela segura e avisos genéricos. | Câmera externa, extensões invasivas, teclado comprometido, root, instrumentação e Android comprometido podem observar dados. Strings e buffers do runtime não têm apagamento determinístico. |
| Vazamento ao copiar ou exportar | Clipboard marcado como sensível, limpeza condicional, exportação autenticada. | Outros destinos podem manter uma cópia, um histórico ou um arquivo parcial. Perder a senha do backup impede restaurá-lo. |
| Rede e dependências | Cadeia TLS, destino público validado, opção desligada por padrão, dependências fixadas e inventário. | Origem pública consultada conhece metadados de rede. Uma dependência ou ambiente de execução comprometido afeta a confiança no app. |
| APK de atualização indevido | Verificação de identidade e assinatura pelo instalador Android. | A distribuição usa o certificado definitivo e depende da custódia dessa chave. Instalações legadas com certificado de depuração precisam do procedimento de transição antes de receber atualizações regulares. |

O modelo cobre as fronteiras examinadas na auditoria local. A avaliação e seus resultados devem ser repetidos após mudanças no codec, no Keystore, na política de assinatura ou nas permissões. [Auditoria](SECURITY-AUDIT.md) · [Segurança](SECURITY.md) · [OWASP MASVS](https://mas.owasp.org/MASVS/)

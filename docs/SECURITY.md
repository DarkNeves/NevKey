# Segurança

## Versão de desenvolvimento

A Etapa 02 aceita apenas dados fictícios nos fluxos de demonstração. O controller do Cofre guarda os registros exclusivamente na memória do processo. A sessão começa com exemplos, e novas contas e alterações são descartadas quando o processo é encerrado. SharedPreferences registra somente tema, estilo, cor e feedback tátil. Desbloqueio e backup aparecem como funcionalidades planejadas.

A lista e a busca deixam a senha fora dos dados exibidos e consultados. O detalhe mascara a senha por padrão. A cópia só acontece sob ação explícita e o canal Android marca o conteúdo como sensível para evitar a prévia padrão nas versões compatíveis. O Android gerencia o ciclo de vida do conteúdo copiado. Os campos de cadastro desabilitam sugestões e aprendizado personalizado do teclado para as amostras.

O manifesto principal deixa o backup automático do Android desabilitado e não pede acesso à Internet. As variantes debug e profile incluem a permissão usada pelo serviço de desenvolvimento do Flutter. O catálogo, os fluxos de conta e o gerador operam localmente.

## Próxima etapa

- Especificar senha-mestra com Argon2id e chave aleatória para o cofre.
- Definir cifra autenticada, formato de dados versionado e migrações.
- Criar a sessão com desbloqueio, bloqueio automático e descarte de dados legíveis.
- Rever clipboard, captura, logs e backup antes de habilitar credenciais reais.
- Testar senha incorreta, interrupções de escrita, arquivos modificados e ausência de registros em claro.

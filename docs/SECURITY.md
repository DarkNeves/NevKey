# Segurança

## Versão de desenvolvimento

O Cofre lista credenciais e notas inventadas, em leitura. As buscas e as amostras do Gerador existem somente em memória. SharedPreferences contém exclusivamente as escolhas de aparência e feedback. O aplicativo identifica Desbloqueio e Backup como planejados.

O manifesto principal não solicita Internet e mantém o backup automático do Android desabilitado por padrão. Os manifestos de debug e profile do Flutter incluem a permissão de Internet para o serviço de desenvolvimento. O código do app não usa rede, telemetria ou serviços remotos. Antes da distribuição, inspecione o manifesto resultante do APK de release.

## Próxima etapa

- Especificar senha-mestra com Argon2id e chave aleatória para o cofre.
- Definir a cifra autenticada, o formato de envelope versionado e as migrações.
- Criar a sessão com bloqueio e descarte de dados legíveis e disponibilizar biometria opcional associada ao Keystore.
- Documentar limites de memória, clipboard, captura, logs e transferência entre aparelhos.
- Implementar backup cifrado e validar integridade e formato antes de restaurar.
- Testar falhas parciais, senha incorreta, arquivos modificados, bloqueio de sessão e ausência de registros em claro antes de aceitar dados reais.

O APK de desenvolvimento serve exclusivamente para testar a interface.

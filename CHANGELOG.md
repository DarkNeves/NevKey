# Histórico de alterações

## 1.3.0 · build 27 · Edição de distribuição

- Atualiza os créditos de desenvolvimento para Dark Neves e vincula o perfil oficial.
- Salva serviços personalizados e modelos de campos no cofre cifrado, com edição em Configurações e restauração por backup. O cadastro reutiliza imagens e estrutura e inicia as credenciais em branco.

## 1.2.0 · build 25 · Edição de distribuição

- Formata CPF, telefones brasileiros e e-mails na apresentação, preservando credenciais armazenadas.
- Harmoniza a tinta monocromática dos cartões e recorta imagens de contas de ponta a ponta.
- Oferece escolha de logotipos em pesquisa opcional no site oficial e no Wikimedia Commons.
- Isola a movimentação e o desfoque dos painéis, virtualiza a grade de ícones por grupo e adiciona um atalho biométrico ilustrado.

## 1.1.6 · build 24 · Edição de distribuição local

- Atualiza os Termos de Uso e o Aviso de Privacidade para a versão 1.1, com data, direitos, contato, exclusão e limites da recuperação.
- Explica as consultas opcionais de logotipos, inclusive os dados técnicos visíveis ao DNS e ao site.

## 1.1.5 · build 23 · Edição de distribuição

- O link NevKey no GitHub mostra o símbolo oficial do destino na seção Sobre.
- A documentação da distribuição distingue este APK da edição pessoal 1.1.4+22 e inclui a seção Sobre na galeria.

## 1.1.3 · build 21

- O catálogo passou a usar símbolos Lucide de serviço e categoria. Os 1.000 registros do app conservaram seus IDs, nomes, aliases, domínios e formulários.
- A personalização manual e as imagens já salvas continuam disponíveis. A consulta opcional de favicons mantém as condições anteriores.
- Atualiza a galeria e os avisos de distribuição. A cópia local de publicação recebeu o histórico sanitizado.
- Mantém o formato do cofre, a assinatura definitiva e as proteções Android.

## 1.1.2 · build 20

- Adiciona o link do repositório oficial do NevKey à seção Sobre. O navegador abre somente quando o usuário aciona o link.
- Prepara a documentação bilíngue, a galeria demonstrativa e os materiais da primeira publicação no GitHub.

## 1.1.1 · build 19

- Corrige os ícones adaptativos Original, Preto e Branco no launcher Android. O monograma mantém suas proporções em uma camada central e o fundo de cada variante preenche toda a máscara do sistema.
- A escolha do ícone continua vinculada aos mesmos Activity Aliases, preservando a configuração na atualização.

## 1.1.0 · 2026-12-25

- Identidade oficial em três variantes, ícone nativo selecionável e nova abertura geométrica que acompanha a inicialização e respeita o movimento reduzido.
- Paleta oficial centralizada, com preservação de temas, acentos, ajustes HEX e fundo ambiental.
- Seção Sobre o NevKey com versão do Android, autoria, crédito ao Streak, documentos locais, licença MIT do código original e avisos de terceiros.
- Termos e aviso de privacidade apresentados no primeiro acesso e depois da autenticação em instalações existentes. Aceite versionado no aparelho e opção de continuar com acesso ao cofre e aos backups.
- Atualização ARM64 para instalações já migradas à assinatura definitiva. O esquema do cofre e os mecanismos de autenticação permanecem os mesmos.

## 1.0.0 · build 17 · 24/12/2026

- O APK ARM64 de transição usa a chave definitiva e a linhagem validada. A variante para Android 13 ou posterior preserva o pacote e usa a proteção nativa de receptores não exportados. O Samsung aceitou a atualização do build 16 para o build 17 e o proprietário confirmou a conferência manual. [Validação](docs/VALIDATION.md#transição-para-100-build-17)
- A compilação release exige o certificado exclusivo do NevKey, verificado pelo SHA-256 público antes de produzir o artefato.
- O desbloqueio biométrico usa um buffer próprio para a chave devolvida pelo Android, permitindo apagá-lo no encerramento da operação.

- Exportação e importação aceitam somente documentos reconhecidos pelo Android. As operações do seletor usam uma fila separada do SQLite do cofre.

- A saída das credenciais inverte a trajetória da abertura. Os cartões terminam abaixo da tela, com geometria preservada, desfoque sincronizado e interação suspensa.
- Copiar ou recortar texto no editor de contas usa o clipboard sensível com o mesmo prazo configurado para a cópia no detalhe.
- Documentos de auditoria, privacidade, ameaças e recuperação, com inventário CycloneDX para ARM64 e critérios de liberação. [Auditoria](docs/SECURITY-AUDIT.md)

## 0.14.0-dev.1 · 2026-12-24

- Pilha de credenciais com escalas visuais de 100%, 95% e 92%, interpoladas nos dois eixos sem alterar as dimensões do layout.
- Entrada da pilha por baixo em 420 ms, com acomodação amortecida, escalonamento discreto e desfoque sincronizado. A saída mantém o movimento e a duração anteriores.
- Malha ambiental com menor saturação e intensidade, campos mais difusos e ciclo contínuo mais lento.

## 0.13.0-dev.1 · 2026-12-24

- Credenciais vizinhas completas durante o carrossel, com campos confidenciais ocultos e ações limitadas ao cartão central assentado.
- Cartões inteiros se deslocam em ambos os eixos e retomam a mola a partir da posição atual, com sobreposição pelo empilhamento.
- Fundo ambiental distribuído por toda a área do Cofre, com uma passagem de shader, três campos difusos e trajetórias cíclicas.

## 0.12.0-dev.1 · 2026-12-24

- Catálogo com nove novas marcas locais e símbolos de categoria durante o carregamento ou quando a marca estiver indisponível. A busca inicial reutiliza o catálogo e as imagens continuam sob demanda.
- Carrossel com passagem contínua entre planos, acomodação por mola e prévias públicas durante o gesto. O eixo vertical aceita arraste sobre o conteúdo e oferece controles de rolagem para detalhes longos.
- Entrada da credencial em 330 ms e fechamento com as regras anteriores. A pintura do painel completo é mantida durante o deslocamento.
- Seletor visual compartilhado com área cromática, espectro, sugestões e HEX validado. Fundo ambiental da mesma família cromática, com confirmação de cores personalizadas.
- Placa de contraste no cofre para manter legível a cor de ícone escolhida.

## 0.11.0-dev.1 · 2026-12-20

- Catálogo offline com 1.000 serviços e 809 logotipos empacotados. Busca por nome, sigla, URL, prefixo e erros curtos, com sugestões para correspondências ambíguas.
- Fundo sólido ou degradê com pontos editáveis, amostras responsivas e editor HEX/HSL. Cores independentes para ícone, detalhes e texto, com prévia e aviso de contraste.
- Cartões mais baixos nos dois eixos e contornos discretos entre planos. Painéis e cartões isolam a pintura para reaproveitar o conteúdo durante transições.
- Categorias personalizadas com símbolos Lucide, cores, renomeação, ordem, filtro e transferência de contas. O payload v6 guarda categorias e tintas dentro do cofre e dos backups cifrados.
- Proteção Android contra captura de tela reativada na compilação de distribuição.

## 0.10.0-dev.1 · 2026-12-20

- Preferências separadas da Aparência, com organização alfabética, por cadastro ou por categoria e carrossel horizontal ou vertical.
- Navegação circular interrompível com inércia e mascaramento imediato. Desvanecimento na transparência do conteúdo para preservar o fundo real durante a rolagem.
- Cores sólidas ou degradês individuais para credenciais. Cor ambiental independente com prévia e modo estático.
- Catálogo offline ampliado de 129 para 322 entradas, com 279 logotipos validados. Correção do PNG truncado do gov.br.
- Botões compartilhados nos painéis e seletor de 98 ícones Lucide. Campos adicionais no bloco principal, com criação pelo nome e valor editável no formulário.
- Payload cifrado v5 para cor e ícone opcionais por conta, com leitura dos formatos anteriores.

## 0.9.0-dev.1 · 2026-12-20

- Cofre em blocos alfabéticos com pesquisa, filtros e carrossel circular na mesma ordem.
- Credenciais de tamanho estável, ações auxiliares mais discretas e opção entre cores dos serviços e cor do aplicativo.
- Catálogo local em painel inferior com busca retomada ao voltar do cadastro.
- Acento sólido em ações e seleções. Desvanecimento de bordas em listas, formulários e painéis com controles fixos.
- Fundo abstrato do Cofre com animação opcional e respeito ao movimento reduzido.

## 0.8.0-dev.1 · 2026-12-13

- Credenciais com degradê de acento e ações por ícones, carrossel com cartões sobrepostos e prévias públicas locais.
- Entrada contínua entre seletor e cadastro, botão Cancelar integrado ao painel, bordas de rolagem foscas e campo de busca alinhado ao centro.
- Configurações separadas por finalidade, 41 cores em oito famílias e controles de densidade, degradê e transparência com restauração independente do cofre.
- Catálogo ampliado com Amazon, bancos e Gov.br. Consulta HTTPS direta de logotipos habilitável nas preferências, desativada por padrão.

## 0.7.0-dev.1 · 2026-12-12

- A pesquisa mantém foco durante a digitação e a atualização dos resultados. O detalhe virou um carrossel filtrado com prévias protegidas. A tela de entrada separa marca e autenticação e abre o campo de senha sob demanda.
- Formulários usam espaçamento de seção comum. A rolagem tem resistência elástica e os seletores continuam da velocidade do gesto. Cápsula e botão de cadastro compartilham um filtro de fundo.
- Catálogo offline de marcas, identificação por alias e domínio e personalização por catálogo, galeria e ícone genérico. O payload v4 preserva imagens e escolhas em backups cifrados. A consulta externa continua desativada no APK de distribuição.

## 0.6.1-dev.1 · 2026-12-12

- Confirmações compactas com desfoque suave, ações destrutivas em vermelho e controles de toque próprios. Seletores em painéis inferiores com arraste e ícones Lucide por categoria.
- Cápsula do Cofre que cede espaço ao botão circular de cadastro ao rolar, com transições sincronizadas e indicador contínuo.
- Campos personalizados confidenciais por padrão, com edição, remoção, revelação e cópia. Persistência e backup cifrados no payload v3 com leitura de v1 e v2.
- Espaçamento dos grupos de cadastro e edição alinhado ao design system.

## 0.6.0-dev.1 · 2026-12-12

- Abertura em painel de marca, primeiro acesso e desbloqueio compactos com teclado, e estados de carregamento e erro compartilhados.
- Cofre com contas agrupadas por divisórias, favoritos em cartões neutros, nomes e identificadores em múltiplas linhas e ação de cadastro no estado vazio.
- Cadastro, edição, detalhe, seletores, Gerador, Configurações, segurança e prévia de aparência reunidos na mesma família de superfícies, campos, linhas e ações.
- Troca imediata do conteúdo das abas com indicador contínuo, cápsula translúcida, trilho adaptativo e ações que mudam para coluna com fonte ampliada.
- Tokens compartilhados de tipografia, medidas, elevação e movimento. Documentação e critérios de implementação fundamentados em `apple-hig` e `apple-design`.

## 0.5.0-dev.1 · 2026-12-06

- Nova linguagem visual para entrada, cofre, cartões de conta e Configurações.
- Modais centralizados com desfoque sincronizado, confirmação em camada leve e ações de conta alinhadas.
- Indicador compartilhado na navegação, favoritos em acesso rápido e estados vazios por contexto.
- Campo de senha com revelação explícita e retorno ao estado oculto ao perder o foco.

## 0.4.0-dev.1 · 2026-12-06

- Cápsula de navegação translúcida, filtros alinhados, cartões neutros, FAB, detalhes flutuantes, avisos de topo e ícones Lucide SVG.
- Modelos específicos para 20 serviços e modelo personalizado. Abertura de conteúdo v1 e gravação cifrada em v2 com preservação dos campos anteriores.
- Pedido automático de biometria forte por entrada, fallback pela senha mestra e animação de abertura.
- Paleta de 14 cores, ajuste personalizado com prévia, três estilos e movimento reduzido.

## 0.3.0-dev.1 · 2026-12-06

- Cofre SQLite privado e criptografado, com persistência e migração de esquema.
- Criação de senha mestra, desbloqueio, biometria forte vinculada ao Keystore e bloqueio de sessão.
- Cadastro permanente, pesquisa em memória, gerador integrado e alteração da senha mestra.
- Área de transferência sensível, proteção de captura e exclusão de cópias automáticas Android.
- Backup versionado e restauração transacional por seletor de arquivos.
- Revisão interna de segurança e testes de regressão.

## 0.2.0-dev.1 · 2026-12-06

- Refinamento da identidade azul com gradientes, cartões de serviço, camadas translúcidas e contraste por tema.
- Barra de navegação flutuante com desfoque e indicador animado em telas compactas, com navegação lateral em telas amplas.
- Cofre como tela inicial, com busca por serviço, conta e identificação e filtros por categoria e favorito.
- Catálogo de serviços offline e opção personalizada. Cadastro, edição e exclusão de contas fictícias em memória.
- Detalhe com senha mascarada, ação de revelar e cópia explícita de usuário, e-mail ou senha.
- Testes do fluxo de contas, temas, tamanho de fonte, navegação adaptativa e movimento reduzido.

## 0.1.0-dev.1 · 2026-12-06

- Fundação Android e Dart com navegação adaptativa para Cofre, Gerador e Configurações.
- Cofre somente leitura com busca, filtros e detalhes de itens fictícios.
- Gerador de amostras em memória com controles de comprimento e caracteres.
- Design system Material 3 com estilos Classic, Minimal e Express, temas claro, escuro, AMOLED e sistema e três cores de destaque.
- Tipografia Manrope empacotada localmente, ícones Lucide, feedback tátil e suporte a movimento reduzido.
- Preferências locais de aparência e feedback, sem persistência de credenciais.
- Estrutura inicial para futuras integrações, desbloqueio e backup. Documentação e testes da fundação.

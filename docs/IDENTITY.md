# Identidade e informações institucionais do NevKey 1.1

## Arte, Android e continuidade

As fontes aprovadas estão em `src/Identidade`. A geração é determinística e usa Python com Pillow como ferramenta de desenvolvimento. Execute `python scripts/generate_nevkey_identity.py` a partir da raiz quando o responsável aprovar novas fontes. O script conserva os PNGs originais, redimensiona versões Flutter e Android sem mudar a proporção e extrai os recortes do monograma usados somente durante o movimento.

No Android 8 ou posterior, os ícones adaptativos usam duas camadas de 108 dp e recebem o recorte do launcher. O fundo opaco estende o degradê amostrado do interior da arte. O primeiro plano conserva apenas o monograma extraído de cada PNG, centralizado com até 48 dp dentro da área segura de 66 dp. Os lançadores legados recebem uma composição própria por densidade. Para regenerar somente os ícones externos, execute `python scripts/generate_nevkey_identity.py --launcher-only`. O splash nativo usa a arte Original estática. O Flutter usa a mesma arte para concluir a abertura e para a autenticação. A biometria segue a inicialização da sessão.

O pacote mantém `MainActivity` como destino comum, com `LauncherOriginal`, `LauncherBlack` e `LauncherWhite` como entradas de lançador. A escolha persiste no PackageManager para o usuário Android. A partir da API 33, a atualização dos aliases é atômica. Nas APIs anteriores, o app ativa o destino primeiro, desativa o anterior imediatamente depois e busca restaurar o estado em caso de erro. A leitura seguinte corrige um estado interrompido. O launcher pode reler o manifesto e o cache em momentos diferentes. Em Samsung One UI, o atalho fixado com a versão antiga pode ficar desatualizado ou precisar ser recolocado na tela inicial. A gaveta consulta o alias ativo. Esse comportamento de cache e atalhos depende da versão e fica para avaliação no Samsung. [Activity aliases](https://developer.android.com/guide/topics/manifest/activity-alias-element) · [Ícones adaptativos](https://developer.android.com/develop/ui/views/launch/icon_design_adaptive) · [Splash](https://developer.android.com/develop/ui/views/launch/splash-screen) · [PackageManager](https://developer.android.com/reference/android/content/pm/PackageManager)

## Documentos locais

`TERMS.md` e `PRIVACY.md` são a fonte da cópia empacotada. Incremente `AppearancePreferences.institutionVersion` e a versão nos documentos ao aprovar mudanças relevantes. O primeiro acesso pede aceite explícito. Em instalações existentes, o aviso aparece depois da autenticação. Adiar registra a versão do aviso, mantém o cofre e o backup acessíveis e deixa a ação de revisão disponível em Sobre o NevKey. A consulta de logotipos continua uma preferência independente. Submeta os textos à revisão jurídica antes de distribuir.

## Licenças e publicação

O exame de procedência inspecionou o histórico local, os cabeçalhos e imports Dart/Kotlin, os registros de ativos, os avisos Manrope e Lucide, as dependências já resolvidas e o SBOM de 1.0.0. Não foram identificados trechos ou recursos do Streak integrados ao código. A licença MIT abrange o código original sob titularidade de Israel Moreno. A distribuição 1.1.3 preserva a identidade oficial e usa símbolos Lucide no catálogo. Os 818 logotipos da cópia privada ficaram fora da árvore pública e de suas capturas. O SBOM registra a licença e a fonte das dependências. Os documentos legais permanecem em revisão profissional. [Licença MIT](https://opensource.org/license/mit) · [Créditos e licenças](THIRD-PARTY.md) · [Inventário](SBOM.cdx.json)

A identidade pública de desenvolvimento é [Dark Neves](https://github.com/DarkNeves). Os avisos de titularidade e a licença mantêm seus termos.

O repositório oficial é `https://github.com/DarkNeves/NevKey`. A opção de build aceita exclusivamente uma URL HTTPS de repositório em `github.com`. O app abre esse destino, o perfil oficial de autoria ou a referência ao Streak apenas após a ação correspondente.

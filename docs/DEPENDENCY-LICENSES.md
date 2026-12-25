# Licenças de dependências do NevKey 1.1.3+21

A revisão resolveu as 47 lacunas de licenciamento do inventário anterior. O [SBOM CycloneDX](SBOM.cdx.json) informa versão, licença e fontes por componente.

| Conjunto | Cobertura | Evidência |
| --- | --- | --- |
| Maven AndroidX, Kotlin e demais bibliotecas Android | 84 coordenadas, com 83 Apache-2.0 e uma BSD-3-Clause | POMs das versões exatas em Google Maven e Maven Central, incluindo metadados aplicáveis. |
| Flutter incorporado ao APK ARM64 | Duas coordenadas, ambas com licença BSD-3-Clause do código do engine | POM oficial Flutter, revisão do engine e licença do código na revisão fixada. As dependências do engine mantêm seus próprios avisos. |
| Pacotes Dart hospedados | 64 coordenadas | Metadados e arquivos oficiais de cada versão em pub.dev. Os arquivos baixados foram comparados com o SHA-256 publicado. O aviso adicional Pigeon referencia a licença BSD do próprio pacote. |
| SDKs e componentes do Flutter | Sete entradas | Licenças upstream do Dart, Flutter e engine, ligadas no inventário. |
| Serviços de plataforma e catálogo | Duas APIs Android e um inventário de ativos | APIs Keystore e SQLite são fornecidas pelo sistema. O catálogo público distribui glifos Lucide com avisos próprios. |

As licenças permissivas identificadas permitem distribuir os respectivos componentes junto ao código original MIT, com preservação das condições e dos avisos de cada licença. A licença do NevKey cobre o código original. O arquivo de avisos da distribuição deve acompanhar o APK. Ele contém os textos fornecidos pelos pacotes Pub, os avisos Android encontrados nos artefatos resolvidos, as licenças da fonte e dos ícones oficiais e a cópia do `NOTICES.Z` já presente no APK. A versão 1.1.3 conserva o grafo de dependências revisado e empacota o catálogo com símbolos licenciados.

A consulta de avisos OSV cobriu os 151 identificadores da validação, incluindo a revisão Flutter, sem encontrar avisos nas respostas. Esse resultado se limita às versões e índices consultados.

[Google Maven](https://developer.android.com/build/remote-repositories) · [Maven Central](https://central.sonatype.com/) · [Pacotes Dart](https://pub.dev/) · [Flutter](https://github.com/flutter/flutter) · [OSV querybatch](https://google.github.io/osv.dev/post-v1-querybatch/)

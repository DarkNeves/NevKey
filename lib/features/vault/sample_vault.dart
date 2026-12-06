enum SampleKind { account, note }

enum SampleSymbol { studio, mail, note, archive }

class SampleVaultItem {
  const SampleVaultItem(
    this.title,
    this.subtitle,
    this.symbol, {
    this.kind = SampleKind.account,
    this.favorite = false,
  });

  final String title;
  final String subtitle;
  final SampleKind kind;
  final SampleSymbol symbol;
  final bool favorite;
}

const sampleVault = [
  SampleVaultItem(
    'Estúdio Horizonte',
    'horizonte.example',
    SampleSymbol.studio,
    favorite: true,
  ),
  SampleVaultItem('Correio Aurora', 'aurora.example', SampleSymbol.mail),
  SampleVaultItem(
    'Rascunho de viagem',
    'Nota de exemplo',
    SampleSymbol.note,
    kind: SampleKind.note,
    favorite: true,
  ),
  SampleVaultItem('Arquivo Lume', 'lume.example', SampleSymbol.archive),
];

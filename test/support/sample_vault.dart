import 'package:nevkey/features/vault/vault_account.dart';

List<VaultAccount> sampleVaultAccounts() {
  final fixtureDate = DateTime(2026, 10, 20);
  return [
    for (final (
          index,
          (serviceId, service, name, username, email, category, favorite),
        )
        in [
          (
            'instagram',
            'Instagram',
            'Perfil de ilustração',
            'ceu.de.papel',
            'arte@nebula.example',
            AccountCategory.social,
            true,
          ),
          (
            'gmail',
            'Gmail',
            'Correio pessoal',
            'caixa.aurora',
            'caixa@aurora.example',
            AccountCategory.email,
            false,
          ),
          (
            'nubank',
            'Nubank',
            'Conta de viagem',
            'viajante.lume',
            'viagem@lume.example',
            AccountCategory.finance,
            true,
          ),
          (
            'netflix',
            'Netflix',
            'Cinema em casa',
            'sala.estelar',
            'cinema@estelar.example',
            AccountCategory.entertainment,
            false,
          ),
          (
            'wifi',
            'Wi-Fi',
            'Rede do estúdio',
            'estudio-visitantes',
            '',
            AccountCategory.network,
            false,
          ),
        ].indexed)
      VaultAccount(
        id: index,
        fields: (
          service: service,
          serviceId: serviceId,
          name: name,
          username: username,
          email: email,
          password: 'Exemplo!Azul#${index + 1}',
          notes: 'Acesso fictício criado para testar o NevKey.',
          category: category,
          favorite: favorite,
        ),
        createdAt: fixtureDate,
        updatedAt: fixtureDate,
      ),
  ];
}

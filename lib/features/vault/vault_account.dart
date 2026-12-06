enum AccountCategory {
  social,
  email,
  finance,
  entertainment,
  work,
  network,
  government,
  other,
}

typedef AccountFields = ({
  String service,
  String? serviceId,
  String name,
  String username,
  String email,
  String password,
  String notes,
  AccountCategory category,
  bool favorite,
});

class VaultAccount {
  const VaultAccount({
    required this.id,
    required this.fields,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final AccountFields fields;
  final DateTime createdAt;
  final DateTime updatedAt;
}

String normalizeVaultQuery(String query) {
  const accents = {
    'á': 'a',
    'à': 'a',
    'ã': 'a',
    'â': 'a',
    'ä': 'a',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ï': 'i',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ü': 'u',
    'ç': 'c',
  };
  return query.toLowerCase().trim().replaceAllMapped(
    RegExp('[áàãâäéêëíïóôõöúüç]'),
    (match) => accents[match[0]]!,
  );
}

import 'service_appearance.dart';
import 'service_templates.dart';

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

typedef CustomField = ({String name, String value, bool confidential});

abstract final class CustomFieldLimits {
  static const count = 64;
  static const name = 128;
  static const value = 4096;
}

class VaultAccount {
  VaultAccount({
    required this.id,
    required this.fields,
    required this.createdAt,
    required this.updatedAt,
    this.profile,
    this.appearance = const ServiceAppearance(),
    List<CustomField> customFields = const [],
  }) : customFields = List.unmodifiable(customFields);

  final int id;
  final AccountFields fields;
  final DateTime createdAt;
  final DateTime updatedAt;
  final AccountProfile? profile;
  final ServiceAppearance appearance;
  final List<CustomField> customFields;

  String get identifier => accountIdentifier(fields, profile);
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

String accountIdentifier(
  AccountFields fields,
  AccountProfile? profile, {
  bool maskCpf = true,
}) {
  final extra = profile?.extra;
  final cpf = extra?[VaultField.cpf];
  final maskedCpf = !maskCpf || cpf == null || cpf.length < 2
      ? cpf
      : '••• ${cpf.substring(cpf.length - 2)}';
  return [
        extra?[VaultField.networkName],
        extra?[VaultField.login],
        if (profile?.bankCpf != true) extra?[VaultField.accountNumber],
        maskedCpf,
        extra?[VaultField.accountNumber],
        extra?[VaultField.phone],
        fields.username,
        fields.email,
      ].whereType<String>().where((value) => value.isNotEmpty).firstOrNull ??
      '';
}

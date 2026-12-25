import 'vault_account.dart' show AccountCategory;

enum VaultField {
  username,
  email,
  password,
  login,
  phone,
  recoveryEmail,
  cpf,
  agency,
  accountNumber,
  networkName,
  onlineId,
  twoStep;

  bool get secret => this == password || this == twoStep;
}

enum SignInMethod { password, code, passkey, google, apple, sso, other }

class AccountProfile {
  AccountProfile({
    required this.method,
    required Map<VaultField, String> extra,
    this.keepLegacyLabel = false,
    this.bankCpf = false,
  }) : extra = Map.unmodifiable(extra);

  final SignInMethod method;
  final Map<VaultField, String> extra;
  final bool keepLegacyLabel;
  final bool bankCpf;
}

class ServiceTemplate {
  const ServiceTemplate(
    this.required,
    this.optional, {
    this.initialMethod = SignInMethod.password,
    this.alternatives = const [],
  });

  final List<VaultField> required;
  final List<VaultField> optional;
  final SignInMethod initialMethod;
  final List<SignInMethod> alternatives;

  Iterable<VaultField> fieldsFor(SignInMethod method) sync* {
    for (final field in [...required, ...optional]) {
      if (field == VaultField.password && method != SignInMethod.password) {
        continue;
      }
      yield field;
    }
  }

  bool requires(VaultField field, SignInMethod method) {
    if (!required.contains(field)) return false;
    return field != VaultField.password || method == SignInMethod.password;
  }

  List<SignInMethod> get methods => [
    initialMethod,
    ...alternatives,
    if (initialMethod != SignInMethod.other) SignInMethod.other,
  ];
}

abstract final class ServiceTemplates {
  static const _external = [
    SignInMethod.google,
    SignInMethod.apple,
    SignInMethod.sso,
  ];
  static const generic = ServiceTemplate(
    [],
    [
      VaultField.username,
      VaultField.email,
      VaultField.password,
      VaultField.phone,
    ],
    alternatives: [SignInMethod.code, SignInMethod.passkey, ..._external],
  );
  static const _user = ServiceTemplate(
    [VaultField.username, VaultField.password],
    [VaultField.email],
  );
  static const _loginUser = ServiceTemplate(
    [VaultField.login, VaultField.password],
    [VaultField.username],
  );
  static const _messaging = ServiceTemplate(
    [VaultField.phone],
    [VaultField.twoStep],
    initialMethod: SignInMethod.code,
  );
  static const _cpf = ServiceTemplate(
    [VaultField.cpf, VaultField.password],
    [VaultField.email],
  );

  static const byService = {
    'instagram': _user,
    'facebook': _loginUser,
    'gmail': ServiceTemplate(
      [VaultField.email, VaultField.password],
      [VaultField.recoveryEmail],
      alternatives: [SignInMethod.passkey],
    ),
    'outlook': ServiceTemplate(
      [VaultField.email, VaultField.password],
      [VaultField.phone],
      alternatives: [SignInMethod.code, SignInMethod.passkey],
    ),
    'nubank': _cpf,
    'bb': ServiceTemplate(
      [VaultField.agency, VaultField.accountNumber, VaultField.password],
      [VaultField.cpf],
    ),
    'netflix': ServiceTemplate(
      [VaultField.login, VaultField.password],
      [],
      alternatives: [SignInMethod.code],
    ),
    'spotify': ServiceTemplate(
      [VaultField.email, VaultField.password],
      [VaultField.phone],
      alternatives: [
        SignInMethod.google,
        SignInMethod.apple,
        SignInMethod.code,
      ],
    ),
    'govbr': _cpf,
    'wifi': ServiceTemplate([VaultField.networkName, VaultField.password], []),
    'work': ServiceTemplate(
      [VaultField.login, VaultField.password],
      [VaultField.email, VaultField.phone],
      alternatives: [SignInMethod.code, SignInMethod.passkey, ..._external],
    ),
    'github': ServiceTemplate(
      [VaultField.login, VaultField.password],
      [],
      alternatives: [SignInMethod.passkey, SignInMethod.sso],
    ),
    'tiktok': ServiceTemplate(
      [VaultField.login, VaultField.password],
      [VaultField.email, VaultField.phone],
      alternatives: [
        SignInMethod.google,
        SignInMethod.apple,
        SignInMethod.code,
      ],
    ),
    'discord': ServiceTemplate(
      [VaultField.login, VaultField.password],
      [VaultField.username],
      alternatives: [SignInMethod.passkey],
    ),
    'amazon': ServiceTemplate(
      [VaultField.login, VaultField.password],
      [],
      alternatives: [SignInMethod.passkey],
    ),
    'steam': ServiceTemplate(
      [VaultField.username, VaultField.password],
      [VaultField.email],
      alternatives: [SignInMethod.code],
    ),
    'playstation': ServiceTemplate(
      [VaultField.email, VaultField.password],
      [VaultField.onlineId],
      alternatives: [SignInMethod.passkey],
    ),
    'roblox': ServiceTemplate(
      [VaultField.username, VaultField.password],
      [VaultField.email],
      alternatives: [SignInMethod.code, SignInMethod.passkey],
    ),
    'telegram': _messaging,
    'whatsapp': _messaging,
  };

  static const _emailService = ServiceTemplate(
    [VaultField.email, VaultField.password],
    [VaultField.recoveryEmail, VaultField.phone],
    alternatives: [SignInMethod.passkey, SignInMethod.code],
  );

  static const _portal = ServiceTemplate(
    [VaultField.login],
    [VaultField.password, VaultField.email],
    alternatives: [SignInMethod.code, SignInMethod.passkey, SignInMethod.sso],
  );

  static ServiceTemplate forService(
    String? id, {
    AccountCategory? catalogCategory,
  }) =>
      byService[id] ??
      switch (catalogCategory) {
        AccountCategory.email => _emailService,
        AccountCategory.finance || AccountCategory.government => _portal,
        _ => generic,
      };
}

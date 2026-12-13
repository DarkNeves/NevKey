import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import '../../core/security/vault_crypto.dart';
import 'service_templates.dart';
import 'vault_account.dart';

Future<Uint8List> encodeAccounts(List<VaultAccount> accounts) =>
    Isolate.run(() {
      if (accounts.length > 10000) throw const FormatException();
      final version = accounts.any((account) => account.customFields.isNotEmpty)
          ? 3
          : 2;
      final ids = <int>{};
      final rows = [
        for (final account in accounts)
          {
            'id': account.id,
            'service': account.fields.service,
            'serviceId': account.fields.serviceId,
            'name': account.fields.name,
            'username': account.fields.username,
            'email': account.fields.email,
            'password': account.fields.password,
            'notes': account.fields.notes,
            'category': account.fields.category.name,
            'favorite': account.fields.favorite,
            'created': account.createdAt.toUtc().toIso8601String(),
            'updated': account.updatedAt.toUtc().toIso8601String(),
            if (account.profile case final profile?)
              'access': {
                'method': profile.method.name,
                'keepLegacyLabel': profile.keepLegacyLabel,
                if (profile.bankCpf) 'bankCpf': true,
                'extra': profile.extra.map(
                  (field, value) => MapEntry(field.name, value),
                ),
              },
            if (account.customFields.isNotEmpty)
              'customFields': [
                for (final field in account.customFields)
                  {
                    'name': field.name,
                    'value': field.value,
                    'confidential': field.confidential,
                  },
              ],
          },
      ];
      for (final row in rows) {
        _readAccount(row, ids, version);
      }
      final bytes = Uint8List.fromList(
        utf8.encode(jsonEncode({'v': version, 'accounts': rows})),
      );
      if (bytes.length > VaultCrypto.maxPayloadBytes) {
        wipeBytes(bytes);
        throw const FormatException();
      }
      return bytes;
    });

Future<List<VaultAccount>> decodeAccounts(Uint8List source) => Isolate.run(() {
  if (source.length > VaultCrypto.maxPayloadBytes) {
    throw const FormatException();
  }
  final data = jsonDecode(utf8.decode(source));
  if (data is! Map<String, dynamic> ||
      data['v'] is! int ||
      !const [1, 2, 3].contains(data['v']) ||
      data['accounts'] is! List ||
      (data['accounts'] as List).length > 10000) {
    throw const FormatException();
  }
  final ids = <int>{};
  return [
    for (final raw in data['accounts'] as List)
      _readAccount(raw, ids, data['v'] as int),
  ];
});

VaultAccount _readAccount(Object? raw, Set<int> ids, int version) {
  if (raw is! Map<String, dynamic>) throw const FormatException();
  final id = raw['id'];
  final favorite = raw['favorite'];
  if (id is! int ||
      id < 0 ||
      id >= 0x7fffffff ||
      !ids.add(id) ||
      favorite is! bool) {
    throw const FormatException();
  }
  String text(String name, [int limit = 1024]) {
    final value = raw[name];
    if (value is! String || value.length > limit) throw const FormatException();
    return value;
  }

  final service = text('service');
  final name = text('name');
  final category = AccountCategory.values.asNameMap()[text('category', 32)];
  final created = DateTime.tryParse(text('created', 48));
  final updated = DateTime.tryParse(text('updated', 48));
  if (service.trim().isEmpty ||
      name.trim().isEmpty ||
      category == null ||
      created == null ||
      updated == null ||
      updated.isBefore(created)) {
    throw const FormatException();
  }
  return VaultAccount(
    id: id,
    createdAt: created.toLocal(),
    updatedAt: updated.toLocal(),
    profile: _readProfile(raw['access']),
    customFields: raw.containsKey('customFields')
        ? _readCustomFields(raw['customFields'], version)
        : const [],
    fields: (
      service: service,
      serviceId: raw['serviceId'] == null ? null : text('serviceId', 160),
      name: name,
      username: text('username'),
      email: text('email'),
      password: text('password', 4096),
      notes: text('notes', 16384),
      category: category,
      favorite: favorite,
    ),
  );
}

List<CustomField> _readCustomFields(Object? raw, int version) {
  if (version != 3 || raw is! List || raw.length > CustomFieldLimits.count) {
    throw const FormatException();
  }
  final fields = <CustomField>[];
  for (final item in raw) {
    if (item is! Map<String, dynamic>) throw const FormatException();
    final name = item['name'];
    final value = item['value'];
    final confidential = item['confidential'];
    if (name is! String ||
        name.trim().isEmpty ||
        name.length > CustomFieldLimits.name ||
        value is! String ||
        value.isEmpty ||
        value.length > CustomFieldLimits.value ||
        confidential is! bool) {
      throw const FormatException();
    }
    fields.add((name: name, value: value, confidential: confidential));
  }
  return fields;
}

AccountProfile? _readProfile(Object? raw) {
  if (raw == null) return null;
  if (raw is! Map<String, dynamic> || raw['extra'] is! Map<String, dynamic>) {
    throw const FormatException();
  }
  final method = SignInMethod.values.asNameMap()[raw['method']];
  final keep = raw['keepLegacyLabel'];
  final bankCpf = raw['bankCpf'] ?? false;
  if (method == null || keep is! bool || bankCpf is! bool) {
    throw const FormatException();
  }
  final extra = <VaultField, String>{};
  for (final entry in (raw['extra'] as Map<String, dynamic>).entries) {
    final field = VaultField.values.asNameMap()[entry.key];
    final value = entry.value;
    if (field == null ||
        value is! String ||
        value.length > 4096 ||
        [
          VaultField.username,
          VaultField.email,
          VaultField.password,
        ].contains(field)) {
      throw const FormatException();
    }
    extra[field] = value;
  }
  return AccountProfile(
    method: method,
    extra: extra,
    keepLegacyLabel: keep,
    bankCpf: bankCpf,
  );
}

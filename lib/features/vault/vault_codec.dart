import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import '../../core/security/vault_crypto.dart';
import 'logo_image.dart';
import 'saved_service.dart';
import 'service_appearance.dart';
import 'service_host.dart';
import 'service_templates.dart';
import 'vault_account.dart';
import 'vault_snapshot.dart';

Future<Uint8List> encodeAccounts(
  List<VaultAccount> accounts, {
  List<VaultCategory> categories = const [],
  List<SavedService> services = const [],
}) => Isolate.run(() {
  if (accounts.length > 10000) throw const FormatException();
  final categoryRows = [
    for (final category in categories)
      {
        'id': category.id,
        'name': category.name,
        'icon': category.icon,
        'ink': category.ink,
        'fill': category.fill,
      },
  ];
  final categoryIds = _readCategories(categoryRows)
      .map((category) => category.id)
      .toSet();
  final version =
      services.isNotEmpty ||
          accounts.any(
            (account) =>
                account.savedServiceId != null ||
                account.serviceTemplate != null,
          )
      ? 7
      : categories.isNotEmpty ||
            accounts.any(
              (account) =>
                  account.categoryId != null ||
                  account.fields.category == AccountCategory.uncategorized ||
                  account.appearance.usesCustomInks,
            )
      ? 6
      : accounts.any((account) => account.appearance.usesExtendedBranding)
      ? 5
      : accounts.any((account) => account.appearance.customized)
      ? 4
      : accounts.any((account) => account.customFields.isNotEmpty)
      ? 3
      : 2;
  final images = <String, int>{};
  final imageData = <LogoImage>[];
  var imageBytes = 0;
  Map<String, Object> encodeAppearance(ServiceAppearance appearance) {
    final logo = appearance.logo;
    int? index;
    if (logo.image case final png?) {
      index = images.putIfAbsent(base64Encode(png.bytes), () {
        imageBytes += png.bytes.length;
        if (imageBytes > LogoImage.maxTotalBytes) {
          throw const FormatException();
        }
        imageData.add(png);
        return imageData.length - 1;
      });
    }
    return {
      'site': ?appearance.website,
      'source': logo.source.name,
      'catalog': ?logo.catalogId,
      'icon': ?logo.genericIcon,
      'image': ?index,
      'iconColor': ?appearance.iconColor,
      'detailColor': ?appearance.detailColor,
      'textColor': ?appearance.textColor,
      if (appearance.cardColor case final color?)
        'card': [color.primary, ?color.middle, ?color.end],
    };
  }

  final serviceRows = [
    for (final service in services)
      {
        'id': service.id,
        'name': service.name,
        'catalog': ?service.catalogId,
        if (service.bankCpf) 'bankCpf': true,
        'category': service.category.builtin.name,
        'categoryId': ?service.category.custom,
        'branding': encodeAppearance(service.appearance),
        'template': _encodeTemplate(service.template),
        'fields': [
          for (final field in service.additionalFields)
            {'name': field.name, 'confidential': field.confidential},
        ],
      },
  ];
  final serviceIds = _readServices(
    serviceRows,
    imageData,
    categoryIds,
  ).map((service) => service.id).toSet();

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
        'categoryId': ?account.categoryId,
        'savedService': ?account.savedServiceId,
        if (account.serviceTemplate case final template?)
          'serviceTemplate': _encodeTemplate(template),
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
        if (account.appearance.customized)
          'branding': encodeAppearance(account.appearance),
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
    _readAccount(row, ids, version, imageData, categoryIds, serviceIds);
  }
  final bytes = Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'v': version,
        'accounts': rows,
        if (version >= 6) 'categories': categoryRows,
        if (version >= 7) 'services': serviceRows,
        if (version >= 4) 'logos': images.keys.toList(growable: false),
      }),
    ),
  );
  if (bytes.length > VaultCrypto.maxPayloadBytes) {
    wipeBytes(bytes);
    throw const FormatException();
  }
  return bytes;
});

Future<List<VaultAccount>> decodeAccounts(Uint8List source) async =>
    (await decodeVault(source)).accounts;

Future<VaultSnapshot> decodeVault(Uint8List source) => Isolate.run(() {
  if (source.length > VaultCrypto.maxPayloadBytes) {
    throw const FormatException();
  }
  final data = jsonDecode(utf8.decode(source));
  if (data is! Map<String, dynamic> ||
      data['v'] is! int ||
      !const [1, 2, 3, 4, 5, 6, 7].contains(data['v']) ||
      data['accounts'] is! List ||
      (data['accounts'] as List).length > 10000) {
    throw const FormatException();
  }
  final version = data['v'] as int;
  final logos = version >= 4 ? _readImages(data['logos']) : const <LogoImage>[];
  final ids = <int>{};
  final categories = version >= 6
      ? _readCategories(data['categories'])
      : const <VaultCategory>[];
  final categoryIds = categories.map((category) => category.id).toSet();
  final services = version >= 7
      ? _readServices(data['services'], logos, categoryIds)
      : const <SavedService>[];
  final serviceIds = services.map((service) => service.id).toSet();
  return VaultSnapshot(
    [
      for (final raw in data['accounts'] as List)
        _readAccount(raw, ids, version, logos, categoryIds, serviceIds),
    ],
    categories: categories,
    services: services,
  );
});

VaultAccount _readAccount(
  Object? raw,
  Set<int> ids,
  int version,
  List<LogoImage> logos,
  Set<int> categoryIds,
  Set<String> serviceIds,
) {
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
  final categoryId = raw['categoryId'];
  final savedServiceId = raw['savedService'];
  final rawTemplate = raw['serviceTemplate'];
  final created = DateTime.tryParse(text('created', 48));
  final updated = DateTime.tryParse(text('updated', 48));
  if (service.trim().isEmpty ||
      name.trim().isEmpty ||
      category == null ||
      (version < 6 && category == AccountCategory.uncategorized) ||
      (categoryId != null &&
          (categoryId is! int ||
              !categoryIds.contains(categoryId) ||
              category != AccountCategory.other)) ||
      (savedServiceId != null &&
          (version < 7 ||
              savedServiceId is! String ||
              !serviceIds.contains(savedServiceId))) ||
      (rawTemplate != null && version < 7) ||
      created == null ||
      updated == null ||
      updated.isBefore(created)) {
    throw const FormatException();
  }
  return VaultAccount(
    id: id,
    categoryId: categoryId as int?,
    savedServiceId: savedServiceId as String?,
    serviceTemplate: rawTemplate == null ? null : _readTemplate(rawTemplate),
    createdAt: created.toLocal(),
    updatedAt: updated.toLocal(),
    profile: _readProfile(raw['access']),
    appearance: raw.containsKey('branding')
        ? _readAppearance(raw['branding'], version, logos)
        : const ServiceAppearance(),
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

Map<String, Object> _encodeTemplate(ServiceTemplate template) => {
  'required': [for (final field in template.required) field.name],
  'optional': [for (final field in template.optional) field.name],
  'method': template.initialMethod.name,
  'alternatives': [for (final method in template.alternatives) method.name],
};

List<T> _readEnumList<T extends Enum>(Object? raw, List<T> values) {
  if (raw is! List || raw.length > values.length) throw const FormatException();
  final byName = values.asNameMap();
  final seen = <T>{};
  for (final name in raw) {
    final value = byName[name];
    if (value == null || !seen.add(value)) throw const FormatException();
  }
  return List.unmodifiable(seen);
}

ServiceTemplate _readTemplate(Object? raw) {
  if (raw is! Map || raw.length != 4) throw const FormatException();
  final required = _readEnumList(raw['required'], VaultField.values);
  final optional = _readEnumList(raw['optional'], VaultField.values);
  final primary = SignInMethod.values.asNameMap()[raw['method']];
  final alternatives = _readEnumList(raw['alternatives'], SignInMethod.values);
  if (required.any(optional.contains) ||
      primary == null ||
      alternatives.contains(primary) ||
      alternatives.contains(SignInMethod.other)) {
    throw const FormatException();
  }
  return ServiceTemplate(
    required,
    optional,
    initialMethod: primary,
    alternatives: alternatives,
  );
}

List<SavedService> _readServices(
  Object? raw,
  List<LogoImage> logos,
  Set<int> categoryIds,
) {
  if (raw is! List || raw.length > SavedService.maxCount) {
    throw const FormatException();
  }
  final services = <SavedService>[];
  final ids = <String>{};
  for (final row in raw) {
    if (row is! Map) throw const FormatException();
    final id = row['id'];
    final name = row['name'];
    final catalogId = row['catalog'];
    final bankCpf = row['bankCpf'] ?? false;
    final category = AccountCategory.values.asNameMap()[row['category']];
    final custom = row['categoryId'];
    final fieldRows = row['fields'];
    if (id is! String ||
        !RegExp(r'^[a-f0-9]{32}$').hasMatch(id) ||
        !ids.add(id) ||
        name is! String ||
        name.isEmpty ||
        name != name.trim() ||
        name.length > SavedService.maxNameLength ||
        (catalogId != null &&
            (catalogId is! String ||
                !RegExp(r'^[a-z0-9-]{1,48}$').hasMatch(catalogId))) ||
        category == null ||
        bankCpf is! bool ||
        (bankCpf && catalogId != 'bb') ||
        (custom != null &&
            (custom is! int ||
                !categoryIds.contains(custom) ||
                category != AccountCategory.other)) ||
        fieldRows is! List ||
        fieldRows.length > CustomFieldLimits.count) {
      throw const FormatException();
    }
    final fields = <ServiceFieldShape>[];
    for (final shape in fieldRows) {
      if (shape is! Map || shape.length != 2) throw const FormatException();
      final label = shape['name'];
      final confidential = shape['confidential'];
      if (label is! String ||
          label.trim().isEmpty ||
          label.length > CustomFieldLimits.name ||
          confidential is! bool) {
        throw const FormatException();
      }
      fields.add((name: label, confidential: confidential));
    }
    final appearance = _readAppearance(row['branding'], 7, logos);
    if (appearance.cardColor != null || appearance.usesCustomInks) {
      throw const FormatException();
    }
    final service = SavedService(
      id: id,
      name: name,
      catalogId: catalogId as String?,
      bankCpf: bankCpf,
      category: (builtin: category, custom: custom as int?),
      template: _readTemplate(row['template']),
      appearance: appearance,
      additionalFields: fields,
    );
    if (services.any(service.conflictsWith)) throw const FormatException();
    services.add(service);
  }
  return services;
}

List<VaultCategory> _readCategories(Object? source) {
  if (source is! List || source.length > VaultCategoryLimits.count) {
    throw const FormatException();
  }
  final ids = <int>{};
  final names = <String>{};
  final categories = <VaultCategory>[];
  for (final raw in source) {
    if (raw is! Map<String, dynamic>) throw const FormatException();
    final id = raw['id'];
    final name = raw['name'];
    final icon = raw['icon'];
    if (id is! int ||
        id < 0 ||
        id >= 0x7fffffff ||
        !ids.add(id) ||
        name is! String ||
        name.trim().isEmpty ||
        name != name.trim() ||
        name.length > VaultCategoryLimits.name ||
        !names.add(normalizeVaultQuery(name)) ||
        icon is! String ||
        !RegExp(r'^[a-z0-9-]{1,48}$').hasMatch(icon)) {
      throw const FormatException();
    }
    categories.add((
      id: id,
      name: name,
      icon: icon,
      ink: _readRgb(raw['ink'], 6) ?? (throw const FormatException()),
      fill: _readRgb(raw['fill'], 6) ?? (throw const FormatException()),
    ));
  }
  return categories;
}

int? _readRgb(Object? value, int version) {
  if (value == null) return null;
  if (version < 6 || value is! int || value < 0 || value > 0xffffff) {
    throw const FormatException();
  }
  return value;
}

List<CustomField> _readCustomFields(Object? raw, int version) {
  if (version < 3 || raw is! List || raw.length > CustomFieldLimits.count) {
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

List<LogoImage> _readImages(Object? source) {
  if (source is! List || source.length > 10000) throw const FormatException();
  final unique = <String>{};
  final images = <LogoImage>[];
  var byteCount = 0;
  for (final image in source) {
    if (image is! String ||
        image.length > ((LogoImage.maxBytes + 2) ~/ 3) * 4 ||
        !unique.add(image)) {
      throw const FormatException();
    }
    final raw = base64Decode(image);
    byteCount += raw.length;
    if (byteCount > LogoImage.maxTotalBytes) throw const FormatException();
    images.add(LogoImage.fromPng(raw));
  }
  return images;
}

ServiceAppearance _readAppearance(
  Object? raw,
  int version,
  List<LogoImage> images,
) {
  if (version < 4 || raw is! Map<String, dynamic>) {
    throw const FormatException();
  }
  final website = raw['site'];
  final source = AccountLogoSource.values.asNameMap()[raw['source']];
  final catalog = raw['catalog'];
  final image = raw['image'];
  final generic = raw['icon'];
  final colors = raw['card'];
  if ((website != null &&
          (website is! String || publicServiceHost(website) != website)) ||
      source == null ||
      (generic != null &&
          (version < 5 ||
              source != AccountLogoSource.generic ||
              generic is! String ||
              !RegExp(r'^[a-z0-9-]{1,48}$').hasMatch(generic))) ||
      (colors != null && version < 5)) {
    throw const FormatException();
  }
  final logo = switch ((source, catalog, image)) {
    (AccountLogoSource.automatic, null, null) => const AccountLogo.automatic(),
    (AccountLogoSource.generic, null, null) => AccountLogo.generic(
      generic as String?,
    ),
    (AccountLogoSource.catalog, final String id, null)
        when RegExp(r'^[a-z0-9-]{1,48}$').hasMatch(id) =>
      AccountLogo.catalog(id),
    (AccountLogoSource.gallery, null, final int id)
        when id >= 0 && id < images.length =>
      AccountLogo.gallery(images[id]),
    (AccountLogoSource.downloaded, null, final int id)
        when website != null && id >= 0 && id < images.length =>
      AccountLogo.downloaded(images[id]),
    _ => throw const FormatException(),
  };
  return ServiceAppearance(
    website: website as String?,
    logo: logo,
    cardColor: _readCardColor(colors),
    iconColor: _readRgb(raw['iconColor'], version),
    detailColor: _readRgb(raw['detailColor'], version),
    textColor: _readRgb(raw['textColor'], version),
  );
}

AccountCardColor? _readCardColor(Object? raw) {
  if (raw == null) return null;
  bool rgb(Object? value) => value is int && value >= 0 && value <= 0xffffff;
  return switch (raw) {
    [final int primary] when rgb(primary) => (
      primary: primary,
      middle: null,
      end: null,
    ),
    [final int primary, final int middle, final int end]
        when rgb(primary) && rgb(middle) && rgb(end) =>
      (primary: primary, middle: middle, end: end),
    _ => throw const FormatException(),
  };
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

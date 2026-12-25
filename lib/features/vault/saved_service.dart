import 'dart:math';

import 'service_appearance.dart';
import 'service_templates.dart';
import 'vault_account.dart';
import 'vault_snapshot.dart';

typedef ServiceFieldShape = ({String name, bool confidential});

class SavedService {
  SavedService({
    required this.id,
    required this.name,
    required this.category,
    required this.appearance,
    required this.template,
    this.catalogId,
    this.bankCpf = false,
    Iterable<ServiceFieldShape> additionalFields = const [],
  }) : additionalFields = List.unmodifiable(additionalFields);

  static const maxCount = 256;
  static const maxNameLength = 140;
  static final _random = Random.secure();

  static String newId() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  final String id;
  final String? catalogId;
  final bool bankCpf;
  final String name;
  final CategoryChoice category;
  final ServiceAppearance appearance;
  final ServiceTemplate template;
  final List<ServiceFieldShape> additionalFields;

  bool matches(String query) {
    final text = normalizeVaultQuery('$name ${appearance.website ?? ''}');
    return normalizeVaultQuery(query)
        .split(RegExp(r'\s+'))
        .every(text.contains);
  }

  SavedService copyWith({
    String? name,
    CategoryChoice? category,
    ServiceAppearance? appearance,
    ServiceTemplate? template,
    Iterable<ServiceFieldShape>? additionalFields,
  }) => SavedService(
    id: id,
    catalogId: catalogId,
    bankCpf: bankCpf,
    name: name ?? this.name,
    category: category ?? this.category,
    appearance: appearance ?? this.appearance,
    template: template ?? this.template,
    additionalFields: additionalFields ?? this.additionalFields,
  );

  bool conflictsWith(SavedService other) {
    final stock = catalogId;
    if (stock != null || other.catalogId != null) {
      return stock != null && stock == other.catalogId;
    }
    final nameKey = normalizeVaultQuery(name).replaceAll(RegExp(r'\s+'), ' ');
    final otherKey = normalizeVaultQuery(other.name)
        .replaceAll(RegExp(r'\s+'), ' ');
    if (nameKey != otherKey) return false;
    final site = appearance.website?.replaceFirst(RegExp(r'^www\.'), '');
    final otherSite = other.appearance.website?.replaceFirst(
      RegExp(r'^www\.'),
      '',
    );
    return site == null || otherSite == null || site == otherSite;
  }
}

class DuplicateSavedService implements Exception {
  const DuplicateSavedService();
}

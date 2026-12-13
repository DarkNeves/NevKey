import 'package:flutter/foundation.dart';

import 'service_appearance.dart';
import 'service_templates.dart';
import 'vault_account.dart';

class VaultController extends ChangeNotifier {
  VaultController(List<VaultAccount> accounts, this._persist)
    : _accounts = List.unmodifiable(accounts);

  final Future<void> Function(List<VaultAccount>) _persist;
  List<VaultAccount> _accounts;
  bool _active = true;
  bool _writing = false;

  int get count => _accounts.length;
  List<VaultAccount> get accounts => _accounts;
  VaultAccount? byId(int id) =>
      _accounts.where((account) => account.id == id).firstOrNull;

  Iterable<VaultAccount> search(
    String query, {
    bool favoritesOnly = false,
    AccountCategory? category,
    required String Function(AccountCategory) categoryLabel,
  }) {
    final terms = normalizeVaultQuery(query).split(RegExp(r'\s+'));
    return _accounts.where((account) {
      final fields = account.fields;
      if ((favoritesOnly && !fields.favorite) ||
          (category != null && fields.category != category)) {
        return false;
      }
      final searchable = normalizeVaultQuery(
        [
          fields.service,
          fields.name,
          fields.username,
          fields.email,
          categoryLabel(fields.category),
          accountIdentifier(fields, account.profile, maskCpf: false),
        ].join(' '),
      );
      return terms.every(searchable.contains);
    });
  }

  AccountLogo? cachedWebsiteLogo(String host) => _accounts
      .where(
        (account) =>
            account.appearance.website == host &&
            account.appearance.logo.source == AccountLogoSource.downloaded,
      )
      .firstOrNull
      ?.appearance
      .logo;

  Future<void> save(
    AccountFields fields, {
    int? id,
    AccountProfile? profile,
    List<CustomField>? customFields,
    ServiceAppearance? appearance,
  }) async {
    final now = DateTime.now();
    final next = [..._accounts];
    if (id == null) {
      final nextId = _accounts.fold<int>(
        0,
        (value, entry) => entry.id >= value ? entry.id + 1 : value,
      );
      next.insert(
        0,
        VaultAccount(
          id: nextId,
          fields: fields,
          createdAt: now,
          updatedAt: now,
          profile: profile,
          customFields: customFields ?? const [],
          appearance: appearance ?? const ServiceAppearance(),
        ),
      );
    } else {
      final index = next.indexWhere((account) => account.id == id);
      if (index < 0) throw StateError('Account unavailable');
      final previous = next[index];
      next[index] = VaultAccount(
        id: id,
        fields: fields,
        createdAt: previous.createdAt,
        profile: profile ?? previous.profile,
        customFields: customFields ?? previous.customFields,
        appearance: appearance ?? previous.appearance,
        updatedAt: now.isBefore(previous.updatedAt) ? previous.updatedAt : now,
      );
    }
    await _commit(next);
  }

  Future<void> delete(int id) =>
      _commit(_accounts.where((a) => a.id != id).toList());

  Future<void> _commit(List<VaultAccount> next) async {
    if (!_active || _writing) throw StateError('Vault unavailable');
    _writing = true;
    try {
      await _persist(next);
      replaceFromStorage(next);
    } finally {
      _writing = false;
    }
  }

  void replaceFromStorage(List<VaultAccount> accounts) {
    if (!_active) return;
    _accounts = List.unmodifiable(accounts);
    notifyListeners();
  }

  @override
  void dispose() {
    _active = false;
    _accounts = const [];
    super.dispose();
  }
}

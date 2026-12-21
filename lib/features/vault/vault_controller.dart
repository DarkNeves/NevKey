import 'package:flutter/foundation.dart';

import 'service_appearance.dart';
import 'service_templates.dart';
import 'vault_account.dart';
import 'vault_snapshot.dart';

class VaultController extends ChangeNotifier {
  VaultController(
    List<VaultAccount> accounts,
    Future<void> Function(List<VaultAccount>) persist,
  ) : this.withSnapshot(
        VaultSnapshot(accounts),
        (snapshot) => persist(snapshot.accounts),
      );

  VaultController.withSnapshot(VaultSnapshot snapshot, this._persist)
    : _accounts = snapshot.accounts,
      _categories = snapshot.categories;

  final Future<void> Function(VaultSnapshot) _persist;
  List<VaultAccount> _accounts;
  List<VaultCategory> _categories;
  bool _active = true;
  bool _writing = false;

  int get count => _accounts.length;
  List<VaultAccount> get accounts => _accounts;
  List<VaultCategory> get categories => _categories;
  VaultSnapshot get snapshot =>
      VaultSnapshot(_accounts, categories: _categories);
  VaultCategory? categoryById(int? id) =>
      _categories.where((category) => category.id == id).firstOrNull;
  VaultAccount? byId(int id) =>
      _accounts.where((account) => account.id == id).firstOrNull;

  Iterable<VaultAccount> search(
    String query, {
    bool favoritesOnly = false,
    AccountCategory? category,
    int? customCategoryId,
    required String Function(AccountCategory) categoryLabel,
  }) {
    final terms = normalizeVaultQuery(query).split(RegExp(r'\s+'));
    return _accounts.where((account) {
      final fields = account.fields;
      if ((favoritesOnly && !fields.favorite) ||
          (category != null &&
              (fields.category != category || account.categoryId != null)) ||
          (customCategoryId != null &&
              account.categoryId != customCategoryId)) {
        return false;
      }
      final searchable = normalizeVaultQuery(
        [
          fields.service,
          fields.name,
          fields.username,
          fields.email,
          categoryById(account.categoryId)?.name ??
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
    CategoryChoice? categoryChoice,
  }) async {
    if (categoryChoice?.custom case final custom?) {
      if (categoryById(custom) == null ||
          fields.category != AccountCategory.other) {
        throw StateError('Category unavailable');
      }
    }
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
          categoryId: categoryChoice?.custom,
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
        categoryId: categoryChoice == null
            ? previous.categoryId
            : categoryChoice.custom,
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

  Future<int> saveCategory({
    int? id,
    required String name,
    required String icon,
    required int ink,
    required int fill,
  }) async {
    final label = name.trim();
    if (label.isEmpty ||
        label.length > VaultCategoryLimits.name ||
        _categories.any(
          (item) =>
              item.id != id &&
              normalizeVaultQuery(item.name) == normalizeVaultQuery(label),
        ) ||
        (id == null && _categories.length >= VaultCategoryLimits.count) ||
        (id != null && categoryById(id) == null)) {
      throw StateError('Invalid category');
    }
    final nextId =
        id ??
        _categories.fold<int>(
          0,
          (previous, item) => item.id < previous ? previous : item.id + 1,
        );
    final category = (
      id: nextId,
      name: label,
      icon: icon,
      ink: ink,
      fill: fill,
    );
    await _commit(
      _accounts,
      categories: [
        for (final previous in _categories)
          previous.id == nextId ? category : previous,
        if (id == null) category,
      ],
    );
    return nextId;
  }

  Future<void> moveCategory(int id, int delta) async {
    final index = _categories.indexWhere((item) => item.id == id);
    final destination = index + delta;
    if (index < 0 || destination < 0 || destination >= _categories.length) {
      return;
    }
    final next = [..._categories];
    next.insert(destination, next.removeAt(index));
    await _commit(_accounts, categories: next);
  }

  Future<void> deleteCategory(int id, CategoryChoice target) async {
    if (target.custom == id ||
        (target.custom != null && categoryById(target.custom) == null) ||
        categoryById(id) == null) {
      throw StateError('Category unavailable');
    }
    await _commit([
      for (final account in _accounts)
        account.categoryId == id ? _recategorize(account, target) : account,
    ], categories: _categories.where((category) => category.id != id).toList());
  }

  VaultAccount _recategorize(VaultAccount account, CategoryChoice target) {
    final fields = account.fields;
    return VaultAccount(
      id: account.id,
      createdAt: account.createdAt,
      updatedAt: account.updatedAt,
      profile: account.profile,
      customFields: account.customFields,
      appearance: account.appearance,
      categoryId: target.custom,
      fields: (
        service: fields.service,
        serviceId: fields.serviceId,
        name: fields.name,
        username: fields.username,
        email: fields.email,
        password: fields.password,
        notes: fields.notes,
        favorite: fields.favorite,
        category: target.builtin,
      ),
    );
  }

  Future<void> _commit(
    List<VaultAccount> next, {
    List<VaultCategory>? categories,
  }) async {
    if (!_active || _writing) throw StateError('Vault unavailable');
    _writing = true;
    try {
      final snapshot = VaultSnapshot(
        next,
        categories: categories ?? _categories,
      );
      await _persist(snapshot);
      replaceFromStorage(snapshot.accounts, categories: snapshot.categories);
    } finally {
      _writing = false;
    }
  }

  void replaceFromStorage(
    List<VaultAccount> accounts, {
    List<VaultCategory>? categories,
  }) {
    if (!_active) return;
    _accounts = List.unmodifiable(accounts);
    if (categories != null) _categories = List.unmodifiable(categories);
    notifyListeners();
  }

  @override
  void dispose() {
    _active = false;
    _accounts = const [];
    _categories = const [];
    super.dispose();
  }
}

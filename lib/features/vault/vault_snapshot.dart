import 'dart:collection';

import 'saved_service.dart';
import 'vault_account.dart';

typedef VaultCategory = ({int id, String name, String icon, int ink, int fill});

abstract final class VaultCategoryLimits {
  static const count = 128;
  static const name = 64;
}

class VaultSnapshot extends IterableBase<VaultAccount> {
  VaultSnapshot(
    Iterable<VaultAccount> accounts, {
    Iterable<VaultCategory> categories = const [],
    Iterable<SavedService> services = const [],
  }) : accounts = List.unmodifiable(accounts),
       categories = List.unmodifiable(categories),
       services = List.unmodifiable(services);

  final List<VaultAccount> accounts;
  final List<VaultCategory> categories;
  final List<SavedService> services;

  @override
  int get length => accounts.length;

  @override
  Iterator<VaultAccount> get iterator => accounts.iterator;
}

typedef CategoryChoice = ({AccountCategory builtin, int? custom});

CategoryChoice builtinCategory(AccountCategory value) =>
    (builtin: value, custom: null);
CategoryChoice customCategory(int id) =>
    (builtin: AccountCategory.other, custom: id);

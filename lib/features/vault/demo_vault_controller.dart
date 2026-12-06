import 'package:flutter/foundation.dart';

import 'sample_vault.dart';
import 'vault_account.dart';

/// Accounts in this controller live only as long as the development session.
class DemoVaultController extends ChangeNotifier {
  DemoVaultController();

  final _accounts = sampleVaultAccounts();
  late int _nextId = _accounts.length;

  int get count => _accounts.length;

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
        ].join(' '),
      );
      return terms.every(searchable.contains);
    });
  }

  void save(AccountFields fields, {int? id}) {
    final today = DateTime.now();
    if (id == null) {
      _accounts.insert(
        0,
        VaultAccount(
          id: _nextId++,
          fields: fields,
          createdAt: today,
          updatedAt: today,
        ),
      );
    } else {
      final index = _accounts.indexWhere((account) => account.id == id);
      final previous = _accounts[index];
      _accounts[index] = VaultAccount(
        id: id,
        fields: fields,
        createdAt: previous.createdAt,
        updatedAt: today,
      );
    }
    notifyListeners();
  }

  void delete(int id) {
    final index = _accounts.indexWhere((account) => account.id == id);
    if (index == -1) return;
    _accounts.removeAt(index);
    notifyListeners();
  }
}

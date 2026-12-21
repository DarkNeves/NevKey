import 'vault_account.dart';
import 'vault_snapshot.dart';

enum VaultOrder { alphabetical, recent, category }

typedef VaultGroup = ({Object? heading, List<VaultAccount> accounts});

List<VaultGroup> groupVaultAccounts(
  Iterable<VaultAccount> matches,
  VaultOrder order, {
  Iterable<VaultCategory> categories = const [],
}) {
  if (order == VaultOrder.recent) {
    final accounts = matches.toList()
      ..sort((a, b) {
        final date = b.createdAt.compareTo(a.createdAt);
        return date == 0 ? b.id.compareTo(a.id) : date;
      });
    return accounts.isEmpty ? [] : [(heading: null, accounts: accounts)];
  }
  final rank = {
    for (final (index, category) in categories.indexed)
      category.id: AccountCategory.values.length + index,
  };
  int categoryRank(VaultAccount account) =>
      rank[account.categoryId] ?? account.fields.category.index;
  final sorted =
      [
        for (final (index, account) in matches.indexed)
          (
            index: index,
            account: account,
            name: normalizeVaultQuery(account.fields.service),
          ),
      ]..sort((a, b) {
        if (order == VaultOrder.category) {
          final category = categoryRank(a.account)
              .compareTo(categoryRank(b.account));
          if (category != 0) return category;
        } else {
          final initial = _initial(a.name).compareTo(_initial(b.name));
          if (initial != 0) return initial;
        }
        final name = a.name.compareTo(b.name);
        return name == 0 ? a.index.compareTo(b.index) : name;
      });
  final groups = <Object, List<VaultAccount>>{};
  for (final entry in sorted) {
    final heading = order == VaultOrder.category
        ? entry.account.categoryId ?? entry.account.fields.category
        : _initial(entry.name);
    (groups[heading] ??= []).add(entry.account);
  }
  return [
    for (final group in groups.entries)
      (heading: group.key, accounts: group.value),
  ];
}

String _initial(String name) {
  if (name.isEmpty) return '';
  final first = name.codeUnitAt(0);
  return first >= 97 && first <= 122 ? name[0] : '';
}

import 'vault_account.dart';

class CatalogService {
  const CatalogService(this.id, this.name, this.category);

  final String id;
  final String name;
  final AccountCategory category;
}

abstract final class ServiceCatalog {
  static const services = [
    CatalogService('instagram', 'Instagram', AccountCategory.social),
    CatalogService('facebook', 'Facebook', AccountCategory.social),
    CatalogService('gmail', 'Gmail', AccountCategory.email),
    CatalogService('outlook', 'Outlook', AccountCategory.email),
    CatalogService('nubank', 'Nubank', AccountCategory.finance),
    CatalogService('bb', 'Banco do Brasil', AccountCategory.finance),
    CatalogService('netflix', 'Netflix', AccountCategory.entertainment),
    CatalogService('spotify', 'Spotify', AccountCategory.entertainment),
    CatalogService('govbr', 'Gov.br', AccountCategory.government),
    CatalogService('wifi', 'Wi-Fi', AccountCategory.network),
    CatalogService('work', 'Conta de trabalho', AccountCategory.work),
    CatalogService('github', 'GitHub', AccountCategory.work),
    CatalogService('tiktok', 'TikTok', AccountCategory.social),
    CatalogService('discord', 'Discord', AccountCategory.social),
    CatalogService('amazon', 'Amazon', AccountCategory.other),
    CatalogService('steam', 'Steam', AccountCategory.entertainment),
    CatalogService('playstation', 'PlayStation', AccountCategory.entertainment),
    CatalogService('roblox', 'Roblox', AccountCategory.entertainment),
    CatalogService('telegram', 'Telegram', AccountCategory.social),
    CatalogService('whatsapp', 'WhatsApp', AccountCategory.social),
  ];

  static Iterable<CatalogService> search(String query) {
    final term = normalizeVaultQuery(query);
    return services.where(
      (service) => normalizeVaultQuery(service.name).contains(term),
    );
  }
}

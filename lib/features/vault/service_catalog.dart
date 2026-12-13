import 'service_host.dart';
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

  static const _moreServices = [
    CatalogService('youtube', 'YouTube', AccountCategory.entertainment),
    CatalogService('googlemeet', 'Google Meet', AccountCategory.work),
    CatalogService('picpay', 'PicPay', AccountCategory.finance),
    CatalogService('mercadopago', 'Mercado Pago', AccountCategory.finance),
    CatalogService('signal', 'Signal', AccountCategory.social),
    CatalogService('protonmail', 'Proton Mail', AccountCategory.email),
    CatalogService('gitlab', 'GitLab', AccountCategory.work),
    CatalogService('notion', 'Notion', AccountCategory.work),
    CatalogService('dropbox', 'Dropbox', AccountCategory.work),
    CatalogService('twitch', 'Twitch', AccountCategory.entertainment),
    CatalogService('riotgames', 'Riot Games', AccountCategory.entertainment),
    CatalogService('epicgames', 'Epic Games', AccountCategory.entertainment),
  ];
  static const _all = [...services, ..._moreServices];
  static final _byId = {for (final service in _all) service.id: service};

  static const _logos = <String, BrandMark>{
    'instagram': BrandMark(
      0xffff0069,
      ['instagram.com', 'instagr.am'],
      ['insta'],
    ),
    'facebook': BrandMark(0xff0866ff, ['facebook.com', 'fb.com'], ['fb']),
    'gmail': BrandMark(
      0xffea4335,
      ['gmail.com', 'mail.google.com', 'googlemail.com'],
      ['google mail'],
    ),
    'nubank': BrandMark(0xff820ad1, ['nubank.com.br'], ['nu pagamentos']),
    'netflix': BrandMark(0xffe50914, ['netflix.com'], []),
    'spotify': BrandMark(0xff1ed760, ['spotify.com'], []),
    'github': BrandMark(0xff181717, ['github.com'], ['git hub']),
    'tiktok': BrandMark(0xff000000, ['tiktok.com'], ['tik tok']),
    'discord': BrandMark(0xff5865f2, ['discord.com', 'discord.gg'], []),
    'steam': BrandMark(
      0xff000000,
      ['steampowered.com', 'steamcommunity.com'],
      ['valve steam'],
    ),
    'playstation': BrandMark(
      0xff0070d1,
      ['playstation.com'],
      ['play station', 'psn'],
    ),
    'roblox': BrandMark(0xff000000, ['roblox.com'], []),
    'telegram': BrandMark(
      0xff26a5e4,
      ['telegram.org', 't.me'],
      ['telegram messenger'],
    ),
    'whatsapp': BrandMark(
      0xff25d366,
      ['whatsapp.com', 'wa.me'],
      ['whats app', 'whats'],
    ),
    'youtube': BrandMark(0xffff0000, ['youtube.com', 'youtu.be'], ['you tube']),
    'googlemeet': BrandMark(0xff00897b, ['meet.google.com'], ['google meet']),
    'picpay': BrandMark(0xff21c25e, ['picpay.com'], ['pic pay']),
    'mercadopago': BrandMark(
      0xff00b1ea,
      ['mercadopago.com', 'mercadopago.com.br'],
      ['mercado pago'],
    ),
    'signal': BrandMark(0xff3b45fd, ['signal.org'], ['signal messenger']),
    'protonmail': BrandMark(
      0xff6d4aff,
      ['proton.me', 'protonmail.com'],
      ['proton mail'],
    ),
    'gitlab': BrandMark(0xfffc6d26, ['gitlab.com'], ['git lab']),
    'notion': BrandMark(0xff000000, ['notion.so', 'notion.com'], []),
    'dropbox': BrandMark(0xff0061ff, ['dropbox.com'], ['drop box']),
    'twitch': BrandMark(0xff9146ff, ['twitch.tv'], []),
    'riotgames': BrandMark(0xffeb0029, ['riotgames.com'], ['riot games']),
    'epicgames': BrandMark(0xff313131, ['epicgames.com'], ['epic games']),
    'bb': BrandMark(null, ['bb.com.br'], ['banco bb']),
  };

  static BrandMark? mark(String? id) => _logos[id];

  static Iterable<CatalogService> get withLogos =>
      _all.where((service) => _logos.containsKey(service.id));

  static String _nameKey(String value) =>
      normalizeVaultQuery(value).replaceAll(RegExp(r'[^a-z0-9]'), '');

  static CatalogService? identify({String? id, String? name, String? website}) {
    final explicit = _byId[id];
    if (explicit != null &&
        _logos.containsKey(explicit.id) &&
        website == null) {
      return explicit;
    }
    final nameKey = _nameKey(name ?? '');
    final host = publicServiceHost(website ?? name ?? '');
    final websiteSupplied = website?.isNotEmpty ?? false;
    final candidates = <CatalogService>{
      if (explicit != null && _logos.containsKey(explicit.id)) explicit,
    };
    final hostMatches = <CatalogService>{};
    for (final candidate in withLogos) {
      final mark = _logos[candidate.id]!;
      if (nameKey.isNotEmpty &&
          (_nameKey(candidate.name) == nameKey ||
              mark.aliases.any((alias) => _nameKey(alias) == nameKey))) {
        candidates.add(candidate);
      }
      if (host != null &&
          mark.domains.any(
            (domain) => domain == host || host.endsWith('.$domain'),
          )) {
        hostMatches.add(candidate);
      }
    }
    if (websiteSupplied && hostMatches.isEmpty && explicit == null) return null;
    candidates.addAll(hostMatches);
    return candidates.length == 1 ? candidates.single : null;
  }

  static Iterable<CatalogService> search(String query) {
    final term = normalizeVaultQuery(query);
    final identified = identify(name: query);
    return [
      ?identified,
      ..._all.where(
        (service) =>
            service != identified &&
            normalizeVaultQuery(service.name).contains(term),
      ),
    ];
  }
}

class BrandMark {
  const BrandMark(this.argb, this.domains, this.aliases);
  final int? argb;
  final List<String> domains;
  final List<String> aliases;
}

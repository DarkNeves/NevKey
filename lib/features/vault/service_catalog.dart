import 'service_host.dart';
import 'vault_account.dart';

part 'service_catalog_expansion.dart';
part 'service_catalog_11.dart';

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
    CatalogService('reddit', "Reddit", AccountCategory.social),
    CatalogService('pinterest', "Pinterest", AccountCategory.social),
    CatalogService('snapchat', "Snapchat", AccountCategory.social),
    CatalogService('x', "X", AccountCategory.social),
    CatalogService('bluesky', "Bluesky", AccountCategory.social),
    CatalogService('mastodon', "Mastodon", AccountCategory.social),
    CatalogService('threads', "Threads", AccountCategory.social),
    CatalogService('tumblr', "Tumblr", AccountCategory.social),
    CatalogService('vimeo', "Vimeo", AccountCategory.social),
    CatalogService('apple', "Apple", AccountCategory.entertainment),
    CatalogService('applemusic', "Apple Music", AccountCategory.entertainment),
    CatalogService('appletv', "Apple TV", AccountCategory.entertainment),
    CatalogService('icloud', "iCloud", AccountCategory.email),
    CatalogService('duckduckgo', "DuckDuckGo", AccountCategory.work),
    CatalogService('firefox', "Firefox", AccountCategory.work),
    CatalogService('googledrive', "Google Drive", AccountCategory.work),
    CatalogService('googlecalendar', "Google Calendar", AccountCategory.work),
    CatalogService('googleplay', "Google Play", AccountCategory.entertainment),
    CatalogService('googlephotos', "Google Photos", AccountCategory.work),
    CatalogService('googledocs', "Google Docs", AccountCategory.work),
    CatalogService('googlesheets', "Google Sheets", AccountCategory.work),
    CatalogService('proton', "Proton", AccountCategory.email),
    CatalogService('zoom', "Zoom", AccountCategory.work),
    CatalogService('uber', "Uber", AccountCategory.other),
    CatalogService('airbnb', "Airbnb", AccountCategory.other),
    CatalogService('bookingdotcom', "Booking.com", AccountCategory.other),
    CatalogService('ebay', "eBay", AccountCategory.other),
    CatalogService('etsy', "Etsy", AccountCategory.other),
    CatalogService('shopee', "Shopee", AccountCategory.other),
    CatalogService('aliexpress', "AliExpress", AccountCategory.other),
    CatalogService('alibabadotcom', "Alibaba.com", AccountCategory.other),
    CatalogService('wish', "Wish", AccountCategory.other),
    CatalogService('ifood', "iFood", AccountCategory.other),
    CatalogService('pagseguro', "PagSeguro", AccountCategory.finance),
    CatalogService('paypal', "PayPal", AccountCategory.finance),
    CatalogService('wise', "Wise", AccountCategory.finance),
    CatalogService('revolut', "Revolut", AccountCategory.finance),
    CatalogService('stripe', "Stripe", AccountCategory.finance),
    CatalogService('binance', "Binance", AccountCategory.finance),
    CatalogService('visa', "Visa", AccountCategory.finance),
    CatalogService('mastercard', "MasterCard", AccountCategory.finance),
    CatalogService('vodafone', "Vodafone", AccountCategory.network),
    CatalogService('vivo', "vivo", AccountCategory.network),
    CatalogService('hbo', "HBO", AccountCategory.entertainment),
    CatalogService('hbomax', "HBO Max", AccountCategory.entertainment),
    CatalogService('crunchyroll', "Crunchyroll", AccountCategory.entertainment),
    CatalogService(
      'paramountplus',
      "Paramount+",
      AccountCategory.entertainment,
    ),
    CatalogService('soundcloud', "SoundCloud", AccountCategory.entertainment),
    CatalogService('tidal', "TIDAL", AccountCategory.entertainment),
    CatalogService('pandora', "Pandora", AccountCategory.entertainment),
    CatalogService('bandcamp', "Bandcamp", AccountCategory.entertainment),
    CatalogService('plex', "Plex", AccountCategory.entertainment),
    CatalogService('kick', "Kick", AccountCategory.entertainment),
    CatalogService('ea', "EA", AccountCategory.entertainment),
    CatalogService('ubisoft', "Ubisoft", AccountCategory.entertainment),
    CatalogService(
      'rockstargames',
      "Rockstar Games",
      AccountCategory.entertainment,
    ),
    CatalogService(
      'humblebundle',
      "Humble Bundle",
      AccountCategory.entertainment,
    ),
    CatalogService('itchdotio', "Itch.io", AccountCategory.entertainment),
    CatalogService('curseforge', "CurseForge", AccountCategory.entertainment),
    CatalogService('chessdotcom', "Chess.com", AccountCategory.entertainment),
    CatalogService('duolingo', "Duolingo", AccountCategory.work),
    CatalogService('coursera', "Coursera", AccountCategory.work),
    CatalogService('udemy', "Udemy", AccountCategory.work),
    CatalogService('edx', "edX", AccountCategory.work),
    CatalogService('khanacademy', "Khan Academy", AccountCategory.work),
    CatalogService('udacity', "Udacity", AccountCategory.work),
    CatalogService('codecademy', "Codecademy", AccountCategory.work),
    CatalogService('stackoverflow', "Stack Overflow", AccountCategory.work),
    CatalogService('npm', "npm", AccountCategory.work),
    CatalogService('docker', "Docker", AccountCategory.work),
    CatalogService('kubernetes', "Kubernetes", AccountCategory.work),
    CatalogService('jira', "Jira", AccountCategory.work),
    CatalogService('confluence', "Confluence", AccountCategory.work),
    CatalogService('trello', "Trello", AccountCategory.work),
    CatalogService('asana', "Asana", AccountCategory.work),
    CatalogService('linear', "Linear", AccountCategory.work),
    CatalogService('figma', "Figma", AccountCategory.work),
    CatalogService('bitbucket', "Bitbucket", AccountCategory.work),
    CatalogService('codeberg', "Codeberg", AccountCategory.work),
    CatalogService('gitbook', "GitBook", AccountCategory.work),
    CatalogService('replit', "Replit", AccountCategory.work),
    CatalogService('digitalocean', "DigitalOcean", AccountCategory.work),
    CatalogService('cloudflare', "Cloudflare", AccountCategory.work),
    CatalogService('vercel', "Vercel", AccountCategory.work),
    CatalogService('netlify', "Netlify", AccountCategory.work),
    CatalogService('firebase', "Firebase", AccountCategory.work),
    CatalogService('supabase', "Supabase", AccountCategory.work),
    CatalogService('anthropic', "Anthropic", AccountCategory.work),
    CatalogService('googlegemini', "Google Gemini", AccountCategory.work),
    CatalogService('perplexity', "Perplexity", AccountCategory.work),
    CatalogService('ollama', "Ollama", AccountCategory.work),
    CatalogService('bitwarden', "Bitwarden", AccountCategory.work),
    CatalogService('dashlane', "Dashlane", AccountCategory.work),
    CatalogService('lastpass', "LastPass", AccountCategory.work),
    CatalogService('okta', "Okta", AccountCategory.work),
    CatalogService('inter', "Inter", AccountCategory.finance),
    CatalogService('bradesco', "Bradesco", AccountCategory.finance),
  ];
  static const _all = [
    ...services,
    ..._moreServices,
    ..._expandedServices,
    ..._additionalServices,
  ];
  static List<CatalogService> get all => _all;

  static AccountCategory? categoryForId(String? id) => _byId[id]?.category;

  static String? assetFor(String? id) {
    final extension = _logos[id]?.assetExtension;
    return extension == null ? null : 'assets/brands/$id.$extension';
  }

  static final _expansionById = {
    for (final service in [..._expandedServices, ..._additionalServices])
      service.id: service,
  };
  static AccountCategory? expansionCategory(String? id) =>
      _expansionById[id]?.category;
  static final _byId = {for (final service in _all) service.id: service};

  static const _logos = <String, BrandMark>{
    ..._expandedBrands,
    ..._additionalMarks,
    'outlook': BrandMark(
      0xff1473c7,
      [
        'outlook.live.com',
        'outlook.com',
        'outlook.office.com',
        'hotmail.com',
        'live.com',
      ],
      ['Microsoft Outlook', 'Hotmail', 'Outlook Web', 'Windows Live Mail'],
      assetExtension: null,
    ),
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
      ['mail.proton.me', 'protonmail.com'],
      ['proton mail'],
    ),
    'gitlab': BrandMark(0xfffc6d26, ['gitlab.com'], ['git lab']),
    'notion': BrandMark(0xff000000, ['notion.so', 'notion.com'], []),
    'dropbox': BrandMark(0xff0061ff, ['dropbox.com'], ['drop box']),
    'twitch': BrandMark(0xff9146ff, ['twitch.tv'], []),
    'riotgames': BrandMark(0xffeb0029, ['riotgames.com'], ['riot games']),
    'epicgames': BrandMark(0xff313131, ['epicgames.com'], ['epic games']),
    'bb': BrandMark(null, ['bb.com.br'], ['banco bb']),
    'reddit': BrandMark(0xffff4500, ["reddit.com"], []),
    'pinterest': BrandMark(0xffbd081c, ["pinterest.com"], []),
    'snapchat': BrandMark(0xfffffc00, ["snapchat.com"], []),
    'x': BrandMark(0xff000000, ["x.com", "twitter.com"], ["twitter"]),
    'bluesky': BrandMark(0xff1185fe, ["bsky.app", "bsky.social"], []),
    'mastodon': BrandMark(0xff6364ff, ["joinmastodon.org"], []),
    'threads': BrandMark(0xff000000, ["threads.com", "threads.net"], []),
    'tumblr': BrandMark(0xff36465d, ["tumblr.com"], []),
    'vimeo': BrandMark(0xff1ab7ea, ["vimeo.com"], []),
    'apple': BrandMark(0xff000000, ["apple.com"], []),
    'applemusic': BrandMark(0xfffa243c, ["music.apple.com"], []),
    'appletv': BrandMark(0xff000000, ["tv.apple.com"], []),
    'icloud': BrandMark(0xff3693f3, ["icloud.com"], []),
    'duckduckgo': BrandMark(0xffde5833, ["duckduckgo.com"], []),
    'firefox': BrandMark(0xffff7139, ["mozilla.org"], []),
    'googledrive': BrandMark(0xff4285f4, ["drive.google.com"], []),
    'googlecalendar': BrandMark(0xff4285f4, ["calendar.google.com"], []),
    'googleplay': BrandMark(0xff414141, ["play.google.com"], []),
    'googlephotos': BrandMark(0xff4285f4, ["photos.google.com"], []),
    'googledocs': BrandMark(0xff4285f4, ["docs.google.com"], []),
    'googlesheets': BrandMark(0xff34a853, [], []),
    'proton': BrandMark(0xff6d4aff, ["proton.me"], []),
    'zoom': BrandMark(0xff0b5cff, ["zoom.us", "zoom.com"], []),
    'uber': BrandMark(0xff000000, ["uber.com"], []),
    'airbnb': BrandMark(0xffff5a5f, ["airbnb.com", "airbnb.com.br"], []),
    'bookingdotcom': BrandMark(
      0xff003a9a,
      ["booking.com"],
      ["booking.com", "booking"],
    ),
    'ebay': BrandMark(0xffe53238, ["ebay.com"], []),
    'etsy': BrandMark(0xfff16521, ["etsy.com"], []),
    'shopee': BrandMark(
      0xffee4d2d,
      ["shopee.com.br", "shopee.com"],
      ["shopee brasil"],
    ),
    'aliexpress': BrandMark(0xffff4747, ["aliexpress.com"], []),
    'alibabadotcom': BrandMark(0xffff6a00, ["alibaba.com"], []),
    'wish': BrandMark(0xff32e476, ["wish.com"], []),
    'ifood': BrandMark(0xffea1d2c, ["ifood.com.br"], []),
    'pagseguro': BrandMark(
      0xffffc801,
      ["pagseguro.uol.com.br", "pagbank.com.br"],
      ["pag bank", "pagbank"],
    ),
    'paypal': BrandMark(0xff002991, ["paypal.com"], []),
    'wise': BrandMark(0xff9fe870, ["wise.com"], []),
    'revolut': BrandMark(0xff191c1f, ["revolut.com"], []),
    'stripe': BrandMark(0xff635bff, ["stripe.com"], []),
    'binance': BrandMark(0xfff0b90b, ["binance.com"], []),
    'visa': BrandMark(0xff1a1f71, ["visa.com"], []),
    'mastercard': BrandMark(0xffeb001b, ["mastercard.com"], []),
    'vodafone': BrandMark(0xffe60000, ["vodafone.com"], []),
    'vivo': BrandMark(0xff415fff, ["vivo.com.br"], []),
    'hbo': BrandMark(0xff000000, ["hbo.com"], []),
    'hbomax': BrandMark(
      0xff000000,
      ["hbomax.com", "max.com"],
      ["max streaming", "hbo max"],
    ),
    'crunchyroll': BrandMark(0xffff5e00, ["crunchyroll.com"], []),
    'paramountplus': BrandMark(0xff0064ff, ["paramountplus.com"], []),
    'soundcloud': BrandMark(0xffff5500, ["soundcloud.com"], []),
    'tidal': BrandMark(0xff000000, ["tidal.com"], []),
    'pandora': BrandMark(0xff224099, ["pandora.com"], []),
    'bandcamp': BrandMark(0xff408294, ["bandcamp.com"], []),
    'plex': BrandMark(0xffebaf00, ["plex.tv"], []),
    'kick': BrandMark(0xff53fc19, ["kick.com"], []),
    'ea': BrandMark(0xff000000, ["ea.com"], []),
    'ubisoft': BrandMark(0xff000000, ["ubisoft.com"], []),
    'rockstargames': BrandMark(0xfffcaf17, ["rockstargames.com"], []),
    'humblebundle': BrandMark(0xffcc2929, ["humblebundle.com"], []),
    'itchdotio': BrandMark(0xfffa5c5c, ["itch.io"], []),
    'curseforge': BrandMark(0xfff16436, ["curseforge.com"], []),
    'chessdotcom': BrandMark(0xff81b64c, ["chess.com"], []),
    'duolingo': BrandMark(0xff58cc02, ["duolingo.com"], []),
    'coursera': BrandMark(0xff0056d2, ["coursera.org"], []),
    'udemy': BrandMark(0xffa435f0, ["udemy.com"], []),
    'edx': BrandMark(0xff02262b, ["edx.org"], []),
    'khanacademy': BrandMark(0xff14bf96, ["khanacademy.org"], []),
    'udacity': BrandMark(0xff02b3e4, ["udacity.com"], []),
    'codecademy': BrandMark(0xff1f4056, ["codecademy.com"], []),
    'stackoverflow': BrandMark(0xfff58025, ["stackoverflow.com"], []),
    'npm': BrandMark(0xffcb3837, ["npmjs.com"], []),
    'docker': BrandMark(0xff2496ed, ["docker.com"], []),
    'kubernetes': BrandMark(0xff326ce5, ["kubernetes.io"], []),
    'jira': BrandMark(0xff0052cc, ["jira.com"], []),
    'confluence': BrandMark(0xff172b4d, ["confluence.com"], []),
    'trello': BrandMark(0xff0052cc, ["trello.com"], []),
    'asana': BrandMark(0xfff06a6a, ["asana.com"], []),
    'linear': BrandMark(0xff5e6ad2, ["linear.app"], []),
    'figma': BrandMark(0xfff24e1e, ["figma.com"], []),
    'bitbucket': BrandMark(0xff0052cc, ["bitbucket.org"], []),
    'codeberg': BrandMark(0xff2185d0, ["codeberg.org"], []),
    'gitbook': BrandMark(0xffbbdde5, ["gitbook.com"], []),
    'replit': BrandMark(0xfff26207, ["replit.com"], []),
    'digitalocean': BrandMark(0xff0080ff, ["digitalocean.com"], []),
    'cloudflare': BrandMark(0xfff38020, ["cloudflare.com"], []),
    'vercel': BrandMark(0xff000000, ["vercel.com"], []),
    'netlify': BrandMark(0xff00c7b7, ["netlify.com"], []),
    'firebase': BrandMark(0xffdd2c00, ["firebase.google.com"], []),
    'supabase': BrandMark(0xff3fcf8e, ["supabase.com"], []),
    'anthropic': BrandMark(
      0xff191919,
      ["anthropic.com", "claude.ai"],
      ["claude"],
    ),
    'googlegemini': BrandMark(0xff8e75b2, ["gemini.google.com"], ["gemini"]),
    'perplexity': BrandMark(0xff1fb8cd, ["perplexity.ai"], []),
    'ollama': BrandMark(0xff000000, ["ollama.com"], []),
    'bitwarden': BrandMark(0xff175ddc, ["bitwarden.com"], []),
    'dashlane': BrandMark(0xff0e353d, ["dashlane.com"], []),
    'lastpass': BrandMark(0xffd32d27, ["lastpass.com"], []),
    'okta': BrandMark(0xff007dc1, ["okta.com"], []),
    'amazon': BrandMark(
      null,
      [
        "www.amazon.com.br",
        "amazon.com",
        "amazon.com.br",
        "amazon.co.uk",
        "amazon.de",
        "amazon.es",
        "amazon.fr",
        "amazon.ca",
        "amazon.com.mx",
        "amazon.it",
        "amazon.com.au",
        "amazon.co.jp",
      ],
      ["amazon brasil", "amazon shopping", "amazon br"],
    ),
    'inter': BrandMark(
      null,
      ["inter.co", "bancointer.com.br"],
      ["banco inter", "inter bank"],
    ),
    'bradesco': BrandMark(
      null,
      ["banco.bradesco", "bradesco.com.br"],
      ["banco bradesco"],
    ),
    'govbr': BrandMark(
      0xff1351b4,
      ["www.gov.br", "gov.br", "acesso.gov.br", "sso.acesso.gov.br"],
      ["gov br", "portal gov br", "governo digital", "conta gov br", "govbr"],
      assetExtension: 'png',
    ),
  };

  static BrandMark? mark(String? id) => _logos[id];

  static (int, int, int)? credentialColors(String? id) => switch (id) {
    'github' => (0xff53555f, 0xff2e3039, 0xff12141a),
    'tiktok' => (0xff176b70, 0xff241b2d, 0xff7b2653),
    'amazon' => (0xff87501c, 0xff332d29, 0xff171c27),
    'spotify' => (0xff177648, 0xff154031, 0xff101e1b),
    'instagram' => (0xff543891, 0xff9c2a64, 0xffa1532d),
    'discord' => (0xff505cc0, 0xff3c347e, 0xff25244f),
    'nubank' => (0xff8e37aa, 0xff632376, 0xff332054),
    'netflix' => (0xff952630, 0xff4a2026, 0xff19171d),
    'playstation' => (0xff235b9e, 0xff193c72, 0xff151e40),
    'bb' => (0xffa98508, 0xff4f6022, 0xff192c29),
    'inter' => (0xffa64c23, 0xff713a20, 0xff332825),
    'bradesco' => (0xffa52b48, 0xff641d38, 0xff331a30),
    _ => null,
  };

  static Iterable<CatalogService> get withLogos =>
      _all.where((service) => _logos[service.id]?.assetExtension != null);

  static final _nonAlphanumeric = RegExp(r'[^a-z0-9]');

  static String _nameKey(String value) =>
      normalizeVaultQuery(value).replaceAll(_nonAlphanumeric, '');

  static final _names = _index(
    (service) => [service.name, ...?_logos[service.id]?.aliases],
    _nameKey,
  );
  static final _namesByLength = _groupNamesByLength();

  static Map<int, List<MapEntry<String, Set<CatalogService>>>>
  _groupNamesByLength() {
    final groups = <int, List<MapEntry<String, Set<CatalogService>>>>{};
    for (final entry in _names.entries) {
      (groups[entry.key.length] ??= []).add(entry);
    }
    return groups;
  }

  static final _domains = _index(
    (service) => _logos[service.id]?.domains ?? const [],
    (name) => name,
  );
  static final _searchText = {
    for (final service in _all)
      service.id: normalizeVaultQuery(
        [
          service.name,
          ...?_logos[service.id]?.aliases,
          ...?_logos[service.id]?.domains,
        ].join(' '),
      ),
  };

  static Map<String, Set<CatalogService>> _index(
    Iterable<String> Function(CatalogService) values,
    String Function(String) normalize,
  ) {
    final index = <String, Set<CatalogService>>{};
    for (final service in _all) {
      for (final value in values(service)) {
        final key = normalize(value);
        if (key.isNotEmpty) (index[key] ??= {}).add(service);
      }
    }
    return index;
  }

  static Set<CatalogService> _hostCandidates(String? host) {
    if (host == null) return const {};
    final labels = host.split('.');
    for (var i = 0; i < labels.length - 1; i++) {
      final suffix = labels.skip(i).join('.');
      if (suffix == 'gov.br' && host != 'gov.br' && host != 'www.gov.br') {
        continue;
      }
      final match = _domains[suffix];
      if (match != null) return match;
    }
    return const {};
  }

  static String? publicSite({String? id, String? name}) {
    final identities = _names[_nameKey(name ?? '')];
    final identity =
        id ?? (identities?.length == 1 ? identities!.single.id : null);
    return _logos[identity]?.domains.firstOrNull;
  }

  static CatalogService? identify({
    String? id,
    String? name,
    String? website,
    bool approximate = true,
  }) {
    final explicit = _byId[id];
    if (explicit != null &&
        _logos.containsKey(explicit.id) &&
        website == null) {
      return explicit;
    }
    final host = publicServiceHost(website ?? name ?? '');
    final hostMatches = _hostCandidates(host);
    if (website?.isNotEmpty == true &&
        hostMatches.isEmpty &&
        explicit == null) {
      return null;
    }
    final candidates = <CatalogService>{
      if (explicit != null && _logos.containsKey(explicit.id)) explicit,
      ...?_names[_nameKey(name ?? '')]?.where(
        (candidate) => _logos.containsKey(candidate.id),
      ),
      ...hostMatches,
    };
    if (candidates.isNotEmpty || website != null || host != null) {
      return candidates.length == 1 ? candidates.single : null;
    }
    if (!approximate) return null;
    final likely = suggestions(name ?? '');
    return likely.length == 1 ? likely.single : null;
  }

  static List<CatalogService> suggestions(String input) {
    if (input.length > 64 || input.contains('@') || input.contains('/')) {
      return const [];
    }
    final term = _nameKey(input);
    if (term.isEmpty) return const [];
    final exact = _names[term];
    if (exact != null) return exact.take(5).toList();
    if (term.length < 4) return const [];

    final prefixes = <CatalogService>{};
    for (final entry in _names.entries) {
      if (entry.key.startsWith(term)) prefixes.addAll(entry.value);
      if (prefixes.length >= 5) break;
    }
    if (prefixes.isNotEmpty) return prefixes.take(5).toList();

    final matches = <CatalogService>{};
    final limit = term.length >= 8 ? 2 : 1;
    var best = limit;
    final nearby = [
      for (var offset = -limit; offset <= limit; offset++)
        ...?_namesByLength[term.length + offset],
    ];
    for (final entry in nearby) {
      if ((entry.key.length - term.length).abs() > best) continue;
      final distance = _editDistance(term, entry.key, best);
      if (distance > best) continue;
      if (distance < best) {
        matches.clear();
        best = distance;
      }
      matches.addAll(entry.value);
    }
    return matches.take(5).toList();
  }

  static int _editDistance(String a, String b, int limit) {
    var previous = List.generate(b.length + 1, (index) => index);
    var earlier = List<int>.filled(b.length + 1, limit + 1);
    var current = List<int>.filled(b.length + 1, limit + 1);
    for (var i = 1; i <= a.length; i++) {
      current.fillRange(0, current.length, limit + 1);
      current[0] = i;
      final start = (i - limit).clamp(1, b.length);
      final end = (i + limit).clamp(1, b.length);
      var best = limit + 1;
      for (var j = start; j <= end; j++) {
        final deletion = previous[j] + 1;
        final insertion = current[j - 1] + 1;
        final substitution = previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1);
        var cost = deletion < insertion ? deletion : insertion;
        if (substitution < cost) cost = substitution;
        if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
          final transposition = earlier[j - 2] + 1;
          if (transposition < cost) cost = transposition;
        }
        current[j] = cost;
        if (cost < best) best = cost;
      }
      if (best > limit) return limit + 1;
      final reusable = earlier;
      earlier = previous;
      previous = current;
      current = reusable;
    }
    return previous[b.length];
  }

  static List<CatalogService> brandingSuggestions({
    required String name,
    String? website,
  }) {
    final host = publicServiceHost(website ?? name);
    final exact = _names[_nameKey(name)];
    return <CatalogService>{
      ..._hostCandidates(host),
      if (host != null) ...?exact else ...suggestions(name),
    }.take(5).toList();
  }

  static List<CatalogService> search(String query) {
    final term = normalizeVaultQuery(query);
    if (term.isEmpty) return _all;
    final identified = identify(name: query);
    return [
      ?identified,
      ..._all.where(
        (service) =>
            service != identified && _searchText[service.id]!.contains(term),
      ),
    ];
  }
}

class BrandMark {
  const BrandMark(
    this.argb,
    this.domains,
    this.aliases, {
    this.assetExtension = "svg",
  });
  final int? argb;
  final List<String> domains;
  final List<String> aliases;
  final String? assetExtension;
}

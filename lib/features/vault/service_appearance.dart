import 'logo_image.dart';

enum AccountLogoSource { automatic, generic, catalog, gallery, downloaded }

class ServiceAppearance {
  const ServiceAppearance({
    this.website,
    this.logo = const AccountLogo.automatic(),
    this.cardColor,
    this.iconColor,
    this.detailColor,
    this.textColor,
  });

  final String? website;
  final AccountLogo logo;
  final AccountCardColor? cardColor;
  final int? iconColor;
  final int? detailColor;
  final int? textColor;

  bool get usesCustomInks =>
      iconColor != null || detailColor != null || textColor != null;

  bool get customized =>
      website != null ||
      logo.source != AccountLogoSource.automatic ||
      cardColor != null ||
      usesCustomInks;

  bool get usesExtendedBranding =>
      cardColor != null || logo.genericIcon != null;
}

typedef AccountCardColor = ({int primary, int? middle, int? end});

class AccountLogo {
  const AccountLogo.automatic() : this._(AccountLogoSource.automatic);
  const AccountLogo.generic([String? icon])
    : this._(AccountLogoSource.generic, genericIcon: icon);
  const AccountLogo.catalog(String id)
    : this._(AccountLogoSource.catalog, catalogId: id);
  const AccountLogo.gallery(LogoImage png)
    : this._(AccountLogoSource.gallery, image: png);
  const AccountLogo.downloaded(LogoImage png)
    : this._(AccountLogoSource.downloaded, image: png);

  const AccountLogo._(
    this.source, {
    this.catalogId,
    this.image,
    this.genericIcon,
  });

  final AccountLogoSource source;
  final String? catalogId;
  final LogoImage? image;
  final String? genericIcon;
}

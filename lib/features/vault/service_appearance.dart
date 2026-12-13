import 'logo_image.dart';

enum AccountLogoSource { automatic, generic, catalog, gallery, downloaded }

class ServiceAppearance {
  const ServiceAppearance({
    this.website,
    this.logo = const AccountLogo.automatic(),
  });

  final String? website;
  final AccountLogo logo;

  bool get customized =>
      website != null || logo.source != AccountLogoSource.automatic;
}

class AccountLogo {
  const AccountLogo.automatic() : this._(AccountLogoSource.automatic);
  const AccountLogo.generic() : this._(AccountLogoSource.generic);
  const AccountLogo.catalog(String id)
    : this._(AccountLogoSource.catalog, catalogId: id);
  const AccountLogo.gallery(LogoImage png)
    : this._(AccountLogoSource.gallery, image: png);
  const AccountLogo.downloaded(LogoImage png)
    : this._(AccountLogoSource.downloaded, image: png);

  const AccountLogo._(this.source, {this.catalogId, this.image});

  final AccountLogoSource source;
  final String? catalogId;
  final LogoImage? image;
}

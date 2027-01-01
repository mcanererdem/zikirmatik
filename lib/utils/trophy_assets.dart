/// Paths to generated trophy PNGs (`assets/generated/trophies/`).
abstract final class TrophyAssets {
  static const String bronze = 'assets/generated/trophies/trophy_bronze.png';
  static const String silver = 'assets/generated/trophies/trophy_silver.png';
  static const String gold = 'assets/generated/trophies/trophy_gold.png';
  static const String diamond = 'assets/generated/trophies/trophy_diamond.png';
  static const String platinum = 'assets/generated/trophies/trophy_platinum.png';

  static const String catBronze = 'assets/generated/cat/charm_bronze.png';
  static const String catSilver = 'assets/generated/cat/charm_silver.png';
  static const String catGold = 'assets/generated/cat/charm_gold.png';
  static const String catDiamond = 'assets/generated/cat/charm_diamond.png';
  static const String catPlatinum = 'assets/generated/cat/charm_platinum.png';
  static const String catSitting = 'assets/generated/cat/cat_sitting.png';
  static const String catAwake = 'assets/generated/cat/cat_awake.png';

  static String pathForCupId(String cupId, {bool catTheme = false}) {
    if (catTheme) {
      switch (cupId) {
        case 'bronze_kupa':
          return catBronze;
        case 'silver_kupa':
          return catSilver;
        case 'gold_kupa':
          return catGold;
        case 'diamond_kupa':
          return catDiamond;
        case 'platinum_kupa':
          return catPlatinum;
        case 'daily_warrior':
          return '';
        default:
          return catBronze;
      }
    }
    switch (cupId) {
      case 'bronze_kupa':
        return bronze;
      case 'silver_kupa':
        return silver;
      case 'gold_kupa':
        return gold;
      case 'diamond_kupa':
        return diamond;
      case 'platinum_kupa':
        return platinum;
      case 'daily_warrior':
        return '';
      default:
        return bronze;
    }
  }
}

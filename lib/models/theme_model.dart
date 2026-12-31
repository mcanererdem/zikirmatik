import 'package:flutter/material.dart';

enum AppThemeMode {
  calm,
  cat,
  oceanBlue,
  emeraldGreen,
  rosePink,
  darkMode,
}

class ThemeConfig {
  final String id;
  final String nameTr;
  final String nameEn;
  final String nameAr;
  final String nameId;
  final String nameUr;
  final String nameBn;
  final String nameMs;
  final String nameFa;
  final String nameFr;
  final String nameZh;
  final String nameJa;
  final String nameRu;
  final String nameDe;
  final String nameSw;
  final String nameHa;
  final AppThemeMode mode;
  final LinearGradient backgroundGradient;
  final LinearGradient buttonGradient;
  final LinearGradient goldGradient;
  final Color accentColor;
  final Color primaryColor;
  final Color textColor;
  final String? lightBackgroundAsset;
  final String? darkBackgroundAsset;
  
  // Dark mode özellikleri
  final LinearGradient? darkBackgroundGradient;
  final LinearGradient? darkButtonGradient;
  final Color? darkAccentColor;
  final Color? darkPrimaryColor;
  final Color? darkTextColor;

  // Helper methods
  Color get backgroundColor {
    return backgroundGradient.colors.first;
  }

  ThemeConfig({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.nameAr,
    required this.nameId,
    required this.nameUr,
    required this.nameBn,
    required this.nameMs,
    required this.nameFa,
    required this.nameFr,
    required this.nameZh,
    required this.nameJa,
    required this.nameRu,
    required this.nameDe,
    required this.nameSw,
    required this.nameHa,
    required this.mode,
    required this.backgroundGradient,
    required this.buttonGradient,
    required this.goldGradient,
    required this.accentColor,
    required this.primaryColor,
    required this.textColor,
    this.lightBackgroundAsset,
    this.darkBackgroundAsset,
    this.darkBackgroundGradient,
    this.darkButtonGradient,
    this.darkAccentColor,
    this.darkPrimaryColor,
    this.darkTextColor,
  });
}

class AppThemes {
  static const String defaultThemeId = 'calm';

  static final List<ThemeConfig> themes = [
    // Default: warm dusk calm counter
    ThemeConfig(
      id: 'calm',
      nameTr: 'Sakin',
      nameEn: 'Calm',
      nameAr: 'هادئ',
      nameId: 'Tenang',
      nameUr: 'پرسکون',
      nameBn: 'শান্ত',
      nameMs: 'Tenang',
      nameFa: 'آرام',
      nameFr: 'Calme',
      nameZh: '静谧',
      nameJa: '穏やか',
      nameRu: 'Спокойствие',
      nameDe: 'Ruhig',
      nameSw: 'Tulivu',
      nameHa: 'Natsuwa',
      mode: AppThemeMode.calm,
      backgroundGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFE8D7C3),
          Color(0xFFDCC4AA),
          Color(0xFFCDB394),
        ],
      ),
      darkBackgroundGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF1C1410),
          Color(0xFF241A14),
          Color(0xFF1A120E),
        ],
      ),
      buttonGradient: const LinearGradient(
        colors: [
          Color(0xFF3A2A22),
          Color(0xFF2A1E18),
        ],
      ),
      darkButtonGradient: const LinearGradient(
        colors: [
          Color(0xFF2A211C),
          Color(0xFF1E1713),
        ],
      ),
      goldGradient: const LinearGradient(
        colors: [
          Color(0xFFD4B06A),
          Color(0xFFC49A4A),
        ],
      ),
      accentColor: const Color(0xFF8A5A32),
      darkAccentColor: const Color(0xFFE8D3B0),
      primaryColor: const Color(0xFF6B4428),
      darkPrimaryColor: const Color(0xFF1C1410),
      textColor: const Color(0xFF3B2A20),
      darkTextColor: const Color(0xFFF3E6D4),
    ),
    // Selectable cat theme, not the default
    ThemeConfig(
      id: 'cat',
      nameTr: 'Kedi',
      nameEn: 'Cat',
      nameAr: 'قطة',
      nameId: 'Kucing',
      nameUr: 'بلی',
      nameBn: 'বিড়াল',
      nameMs: 'Kucing',
      nameFa: 'گربه',
      nameFr: 'Chat',
      nameZh: '猫咪',
      nameJa: 'ねこ',
      nameRu: 'Кошка',
      nameDe: 'Katze',
      nameSw: 'Paka',
      nameHa: 'Kyanwa',
      mode: AppThemeMode.cat,
      backgroundGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFBF6EE),
          Color(0xFFF6EDE3),
          Color(0xFFF3E6D6),
        ],
      ),
      darkBackgroundGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF3A2C24),
          Color(0xFF2E231C),
          Color(0xFF241C16),
        ],
      ),
      buttonGradient: const LinearGradient(
        colors: [
          Color(0xFFFFF8F0),
          Color(0xFFF6EDE3),
        ],
      ),
      darkButtonGradient: const LinearGradient(
        colors: [
          Color(0xFF4A382C),
          Color(0xFF3A2C24),
        ],
      ),
      goldGradient: const LinearGradient(
        colors: [
          Color(0xFFD4A574),
          Color(0xFFC4895A),
        ],
      ),
      accentColor: const Color(0xFFC4895A),
      darkAccentColor: const Color(0xFFE0B48A),
      primaryColor: const Color(0xFF8A5A3A),
      darkPrimaryColor: const Color(0xFF2E231C),
      textColor: const Color(0xFF5C3A24),
      darkTextColor: const Color(0xFFF6EDE3),
    ),
    // 1. Midnight (Mavi gece – sadece mavi tonlar)
    ThemeConfig(
      id: 'ocean_blue',
      nameTr: 'Azur Gece',
      nameEn: 'Azure Night',
      nameAr: 'ليلة لازوردية',
      nameId: 'Malam Azure',
      nameUr: 'ازور رات',
      nameBn: 'অ্যাজুর রাত',
      nameMs: 'Malam Azure',
      nameFa: 'شب لاجوردی',
      nameFr: 'Nuit Azur',
      nameZh: '蔚蓝之夜',
      nameJa: 'アズールナイト',
      nameRu: 'Лазурная Ночь',
      nameDe: 'Azur Nacht',
      nameSw: 'Usiku wa Samawati',
      nameHa: 'Daren Azure',
      mode: AppThemeMode.oceanBlue,
      // LIGHT görünüm: daha aydınlık lacivertler
      backgroundGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF0F172A),
          const Color(0xFF1E3A5F),
          const Color(0xFF2563EB).withValues(alpha: 0.4),
        ],
      ),
      darkBackgroundGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0A0E1A), // Neredeyse siyah
          Color(0xFF0D1929), // Çok koyu lacivert
          Color(0xFF141E2E), // Koyu lacivert
        ],
      ),
      // LIGHT butonlar: bir tık daha parlak mavi
      buttonGradient: const LinearGradient(
        colors: [
          Color(0xFF2563EB), // Parlak mavi
          Color(0xFF38BDF8), // Açık camgöbeği mavi
        ],
      ),
      darkButtonGradient: const LinearGradient(
        colors: [
          Color(0xFF1E2F4F), // Daha koyu mavi
          Color(0xFF2C4A7D), // Koyu mavi
        ],
      ),
      goldGradient: const LinearGradient(
        colors: [
          Color(0xFFF59E0B), // Amber
          Color(0xFFD97706), // Amber koyu
        ],
      ),
      accentColor: const Color(0xFF3B82F6), // Parlak mavi
      darkAccentColor: const Color(0xFF60A5FA), // Daha parlak mavi
      primaryColor: const Color(0xFF1E40AF), // Koyu mavi
      darkPrimaryColor: const Color(0xFF1E3A8A), // Çok koyu mavi
      textColor: const Color(0xFFF3F4F6), // Beyaza yakın gri
      darkTextColor: const Color(0xFFE5E7EB), // Beyaz
    ),
    // 2. Emerald (Yeşil – zümrüt/orman)
    ThemeConfig(
      id: 'emerald_green',
      nameTr: 'Yeşil Vadi',
      nameEn: 'Verdant',
      nameAr: 'أخضر يانع',
      nameId: 'Hijau Segar',
      nameUr: 'سرسبز',
      nameBn: 'সজীব সবুজ',
      nameMs: 'Hijau Segar',
      nameFa: 'سبزِ شاداب',
      nameFr: 'Verdoyant',
      nameZh: '青翠',
      nameJa: 'ヴァーダント',
      nameRu: 'Сочная Зелень',
      nameDe: 'Sattes Grün',
      nameSw: 'Kijani Kibichi',
      nameHa: 'Kore Mai Yawa',
      mode: AppThemeMode.emeraldGreen,
      backgroundGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFD1FAE5), // Çok açık yeşil
          Color(0xFFA7F3D0), // Açık yeşil
          Color(0xFF6EE7B7), // Parlak yeşil
        ],
      ),
      darkBackgroundGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF064E3B), // Çok koyu yeşil
          Color(0xFF065F46), // Koyu yeşil
          Color(0xFF047857), // Orta yeşil
        ],
      ),
      buttonGradient: const LinearGradient(
        colors: [
          Color(0xFF10B981), // Parlak yeşil
          Color(0xFF059669), // Orta yeşil
        ],
      ),
      darkButtonGradient: const LinearGradient(
        colors: [
          Color(0xFF059669), // Koyu yeşil
          Color(0xFF047857), // Çok koyu yeşil
        ],
      ),
      goldGradient: const LinearGradient(
        colors: [
          Color(0xFFFCD34D), // Sarı
          Color(0xFFF59E0B), // Amber
        ],
      ),
      accentColor: const Color(0xFF34D399), // Çok parlak yeşil
      darkAccentColor: const Color(0xFF6EE7B7), // Parlak yeşil
      primaryColor: const Color(0xFF059669), // Orta yeşil
      darkPrimaryColor: const Color(0xFF065F46), // Koyu yeşil
      textColor: const Color(0xFF064E3B), // Koyu yeşil (açık arka planda)
      darkTextColor: const Color(0xFFD1FAE5), // Beyaza yakın yeşil (koyu arka planda)
    ),
    // 3. Rose (Pembe – gül)
    ThemeConfig(
      id: 'rose_pink',
      nameTr: 'Gün Batımı Gülü',
      nameEn: 'Sunset Rose',
      nameAr: 'وردة الغروب',
      nameId: 'Mawar Senja',
      nameUr: 'غروب گلاب',
      nameBn: 'সানসেট রোজ',
      nameMs: 'Mawar Senja',
      nameFa: 'رزِ غروب',
      nameFr: 'Rose du Crépuscule',
      nameZh: '晚霞玫瑰',
      nameJa: 'サンセットローズ',
      nameRu: 'Роза Заката',
      nameDe: 'Abendrose',
      nameSw: 'Waridi la Jioni',
      nameHa: 'Furen Faduwar Rana',
      mode: AppThemeMode.rosePink,
      backgroundGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFDF2F8), // Çok açık pembe
          Color(0xFFFCE7F3), // Açık pembe
          Color(0xFFFBCFE8), // Parlak pembe
        ],
      ),
      darkBackgroundGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF500724), // Çok koyu pembe
          Color(0xFF701A75), // Koyu pembe
          Color(0xFF86198F), // Orta pembe
        ],
      ),
      buttonGradient: const LinearGradient(
        colors: [
          Color(0xFFEC4899), // Parlak pembe
          Color(0xFFDB2777), // Koyu pembe
        ],
      ),
      darkButtonGradient: const LinearGradient(
        colors: [
          Color(0xFFBE185D), // Daha koyu pembe
          Color(0xFF9F1239), // Çok koyu pembe
        ],
      ),
      goldGradient: const LinearGradient(
        colors: [
          Color(0xFFF59E0B), // Amber
          Color(0xFFD97706), // Amber koyu
        ],
      ),
      accentColor: const Color(0xFFF472B6), // Çok parlak pembe
      darkAccentColor: const Color(0xFFF9A8D4), // Parlak pembe
      primaryColor: const Color(0xFFEC4899), // Orta pembe
      darkPrimaryColor: const Color(0xFFBE185D), // Koyu pembe
      textColor: const Color(0xFF831843), // Koyu pembe
      darkTextColor: const Color(0xFFFDF2F8), // Beyaza yakın pembe
    ),
      // 4. Pure Dark (Nötr siyah/gri – mavi yok)
    ThemeConfig(
      id: 'pure_dark',
      nameTr: 'Grafit',
      nameEn: 'Graphite',
      nameAr: 'جرافيت',
      nameId: 'Grafit',
      nameUr: 'گریفائٹ',
      nameBn: 'গ্রাফাইট',
      nameMs: 'Grafit',
      nameFa: 'گرافیت',
      nameFr: 'Graphite',
      nameZh: '石墨',
      nameJa: 'グラファイト',
      nameRu: 'Графит',
      nameDe: 'Graphit',
      nameSw: 'Grafiti',
      nameHa: 'Graphite',
      mode: AppThemeMode.darkMode,
      // LIGHT: nötr koyu gri (mavi ton yok – Midnight’tan ayrı)
      backgroundGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF1C1C1E),
          Color(0xFF2C2C2E),
          Color(0xFF3A3A3C),
        ],
      ),
      darkBackgroundGradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0A0A0A), // Neredeyse siyah
          Color(0xFF141414), // Çok koyu siyah
          Color(0xFF1F1F1F), // Koyu siyah
        ],
      ),
      buttonGradient: const LinearGradient(
        colors: [
          Color(0xFF404040), // Orta gri
          Color(0xFF5A5A5A), // Gri
        ],
      ),
      darkButtonGradient: const LinearGradient(
        colors: [
          Color(0xFF2A2A2A), // Daha koyu gri
          Color(0xFF333333), // Koyu gri
        ],
      ),
      goldGradient: const LinearGradient(
        colors: [
          Color(0xFFFFD700), // Altın
          Color(0xFFFFC700), // Koyu altın
        ],
      ),
      accentColor: const Color(0xFF6B7280), // Gri
      darkAccentColor: const Color(0xFF9CA3AF), // Parlak gri
      primaryColor: const Color(0xFF4B5563), // Orta gri
      darkPrimaryColor: const Color(0xFF374151), // Koyu gri
      textColor: const Color(0xFFE5E7EB), // Açık gri – koyu arka planda okunaklı
      darkTextColor: const Color(0xFFF9FAFB), // Beyaza yakın gri
    ),
  ];

  static ThemeConfig getTheme(String themeId) {
    // Eski tema id'lerini yeni isimlere eşle
    String normalizedId;
    switch (themeId) {
      case 'dark_blue':
      case 'light_blue':
        normalizedId = 'ocean_blue';
        break;
      case 'dark_green':
      case 'light_green':
        normalizedId = 'emerald_green';
        break;
      case 'dark_purple':
      case 'light_purple':
        normalizedId = 'rose_pink';
        break;
      case 'dark_mode':
        normalizedId = 'pure_dark';
        break;
      default:
        normalizedId = themeId;
    }

    return themes.firstWhere(
      (theme) => theme.id == normalizedId,
      orElse: () => themes.firstWhere((theme) => theme.id == defaultThemeId),
    );
  }

  static ThemeConfig getThemeForMode(String themeId, bool isDarkMode) {
    final theme = getTheme(themeId);
    
    if (isDarkMode) {
      // Dark mode versiyonunu oluştur
      return ThemeConfig(
        id: theme.id,
        nameTr: theme.nameTr,
        nameEn: theme.nameEn,
        nameAr: theme.nameAr,
        nameId: theme.nameId,
        nameUr: theme.nameUr,
        nameBn: theme.nameBn,
        nameMs: theme.nameMs,
        nameFa: theme.nameFa,
        nameFr: theme.nameFr,
        nameZh: theme.nameZh,
        nameJa: theme.nameJa,
        nameRu: theme.nameRu,
        nameDe: theme.nameDe,
        nameSw: theme.nameSw,
        nameHa: theme.nameHa,
        mode: theme.mode,
        backgroundGradient: theme.darkBackgroundGradient ?? theme.backgroundGradient,
        buttonGradient: theme.darkButtonGradient ?? theme.buttonGradient,
        goldGradient: theme.goldGradient,
        accentColor: theme.darkAccentColor ?? theme.accentColor,
        primaryColor: theme.darkPrimaryColor ?? theme.primaryColor,
        textColor: theme.darkTextColor ?? theme.textColor,
        lightBackgroundAsset: theme.lightBackgroundAsset,
        darkBackgroundAsset: theme.darkBackgroundAsset,
        darkBackgroundGradient: theme.darkBackgroundGradient,
        darkButtonGradient: theme.darkButtonGradient,
        darkAccentColor: theme.darkAccentColor,
        darkPrimaryColor: theme.darkPrimaryColor,
        darkTextColor: theme.darkTextColor,
      );
    }
    
    return theme;
  }
}

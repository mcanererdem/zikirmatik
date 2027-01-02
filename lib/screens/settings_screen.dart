import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import '../models/theme_model.dart';
import '../utils/app_version.dart';
import '../utils/localizations.dart';
import '../utils/dynamic_localization_helper.dart';
import '../services/settings_service.dart';
import '../services/notification_service.dart';
import '../services/supabase_service.dart';
import '../services/tts_service.dart';
import '../services/secure_storage_service.dart';
import '../utils/daily_warrior_trophy.dart';
import '../utils/leaderboard_identity.dart';
import '../utils/progress_share.dart';
import '../models/user_profile_model.dart';
import '../models/goal_model.dart';
import '../models/zikr_model.dart';
import '../screens/home_page.dart' as home;
import '../widgets/goal_dialog.dart';
import '../screens/about_screen_new.dart';
import '../screens/support_screen_new.dart';
import '../screens/import_export_screen.dart';
import '../widgets/notification_settings_dialog.dart';
import '../ui/app_icons.dart';
import '../ui/calm_style.dart';
import '../ui/theme_atmosphere.dart';
import '../utils/app_log.dart';
import '../utils/cloud_profile_flag.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeConfig themeConfig;
  final AppLocalizations localizations;
  final String currentUserId;
  final Function()? onSettingsChanged;
  final Function(String)? onLanguageChanged;
  /// theme_mode: 'system' | 'light' | 'dark' — MyApp ThemeMode güncellemesi için
  final Function(String)? onThemeModeChanged;

  const SettingsScreen({
    super.key,
    required this.themeConfig,
    required this.localizations,
    required this.currentUserId,
    this.onSettingsChanged,
    this.onLanguageChanged,
    this.onThemeModeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ThemeConfig _currentTheme;
  bool _isDarkMode = false;
  bool _isVibrationOn = true;
  bool _isSoundOn = true;
  bool _isConfettiOn = true;
  bool _isTtsOn = false;
  bool _isReminderEnabled = false;
  bool _isLeaderboardEnabled = false;
  String _currentLanguage = 'tr';
  String _themeModeSelection = 'system';
  final SettingsService _settingsService = SettingsService();
  final NotificationService _notificationService = NotificationService();
  final SupabaseService _supabaseService = SupabaseService();
  final TtsService _ttsService = TtsService();

  @override
  void initState() {
    super.initState();
    _currentTheme = widget.themeConfig;
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final results = await Future.wait<dynamic>([
      _settingsService.getVibration(),
      _settingsService.getSound(),
      _settingsService.getConfetti(),
      _settingsService.getTtsEnabled(),
      _settingsService.getReminderEnabled(),
      _settingsService.getLanguage(),
      _settingsService.getThemeMode(),
      _settingsService.getShowInLeaderboard(),
    ]);
    final vibration = results[0] as bool;
    final sound = results[1] as bool;
    final confetti = results[2] as bool;
    final ttsEnabled = results[3] as bool;
    final reminderEnabled = results[4] as bool;
    final currentLanguage = results[5] as String;
    final themeMode = results[6] as String;
    final showInLeaderboard = results[7] as bool;
    if (showInLeaderboard) {
      await CloudProfileFlag.markCreated();
    }

    // Tema modu: theme_mode kaydına göre (Dark seçili kalır)
    final isSystemDark = WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    final isDarkMode = themeMode == 'dark' || (themeMode == 'system' && isSystemDark);

    // Dynamic localization helper'ı güncelle
    await DynamicLocalizationHelper.setLanguage(currentLanguage);

    if (!mounted) return;
    setState(() {
      _isVibrationOn = vibration;
      _isSoundOn = sound;
      _isConfettiOn = confetti;
      _isTtsOn = ttsEnabled;
      _isReminderEnabled = reminderEnabled;
      _isLeaderboardEnabled = showInLeaderboard;
      _currentLanguage = currentLanguage;
      _themeModeSelection = themeMode;
      _isDarkMode = isDarkMode;
      _currentTheme = AppThemes.getThemeForMode(_currentTheme.id, _isDarkMode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: ThemeAtmosphere.decoration(_currentTheme, context),
        child: SafeArea(
          child: Column(
            children: [
              RepaintBoundary(child: _buildHeader()),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  cacheExtent: 200,
                  addRepaintBoundaries: true,
                  children: [
                    RepaintBoundary(child: _buildGoalsSection()),
                    RepaintBoundary(child: _buildThemeSection()),
                    RepaintBoundary(child: _buildLanguageSection()),
                    RepaintBoundary(child: _buildNotificationSection()),
                    RepaintBoundary(child: _buildSoundSection()),
                    RepaintBoundary(child: _buildAdvancedSection()),
                    RepaintBoundary(child: _buildMoreSection()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  AppIcons.back,
                  color: _currentTheme.textColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                DynamicLocalizationHelper.settings,
                style: ThemeAtmosphere.titleStyle(
                  _currentTheme,
                  size: 24,
                  weight: FontWeight.w700,
                  text: DynamicLocalizationHelper.settings,
                ),
              ),
            ],
          ),
        ),
        ThemeHeaderMotif(theme: _currentTheme),
      ],
    );
  }

  static const Map<String, Map<String, String>> _themeNames = {
    'calm': {'tr': 'Sakin', 'en': 'Calm', 'ar': 'هادئ', 'id': 'Tenang', 'ur': 'پرسکون', 'bn': 'শান্ত', 'ms': 'Tenang', 'fa': 'آرام', 'fr': 'Calme', 'zh': '静谧', 'ja': '穏やか', 'ru': 'Спокойствие', 'de': 'Ruhig', 'sw': 'Tulivu', 'ha': 'Natsuwa'},
    'cat': {'tr': 'Kedi', 'en': 'Cat', 'ar': 'قطة', 'id': 'Kucing', 'ur': 'بلی', 'bn': 'বিড়াল', 'ms': 'Kucing', 'fa': 'گربه', 'fr': 'Chat', 'zh': '猫咪', 'ja': 'ねこ', 'ru': 'Кошка', 'de': 'Katze', 'sw': 'Paka', 'ha': 'Kyanwa'},
    'ocean_blue': {'tr': 'Azur Gece', 'en': 'Azure Night', 'ar': 'ليلة لازوردية', 'id': 'Malam Azure', 'ur': 'ازور رات', 'bn': 'অ্যাজুর রাত', 'ms': 'Malam Azure', 'fa': 'شب لاجوردی', 'fr': 'Nuit Azur', 'zh': '蔚蓝之夜', 'ja': 'アズールナイト', 'ru': 'Лазурная Ночь', 'de': 'Azur Nacht', 'sw': 'Usiku wa Samawati', 'ha': 'Daren Azure'},
    'emerald_green': {'tr': 'Yeşil Vadi', 'en': 'Verdant', 'ar': 'أخضر يانع', 'id': 'Hijau Segar', 'ur': 'سرسبز', 'bn': 'সজীব সবুজ', 'ms': 'Hijau Segar', 'fa': 'سبزِ شاداب', 'fr': 'Verdoyant', 'zh': '青翠', 'ja': 'ヴァーダント', 'ru': 'Сочная Зелень', 'de': 'Sattes Grün', 'sw': 'Kijani Kibichi', 'ha': 'Kore Mai Yawa'},
    'rose_pink': {'tr': 'Gün Batımı Gülü', 'en': 'Sunset Rose', 'ar': 'وردة الغروب', 'id': 'Mawar Senja', 'ur': 'غروب گلاب', 'bn': 'সানসেট রোজ', 'ms': 'Mawar Senja', 'fa': 'رزِ غروب', 'fr': 'Rose du Crépuscule', 'zh': '晚霞玫瑰', 'ja': 'サンセットローズ', 'ru': 'Роза Заката', 'de': 'Abendrose', 'sw': 'Waridi la Jioni', 'ha': 'Furen Faduwar Rana'},
    'pure_dark': {'tr': 'Grafit', 'en': 'Graphite', 'ar': 'جرافيت', 'id': 'Grafit', 'ur': 'گریفائٹ', 'bn': 'গ্রাফাইট', 'ms': 'Grafit', 'fa': 'گرافیت', 'fr': 'Graphite', 'zh': '石墨', 'ja': 'グラファイト', 'ru': 'Графит', 'de': 'Graphit', 'sw': 'Grafiti', 'ha': 'Graphite'},
  };

  String _getThemeDisplayName(String themeId) {
    final names = _themeNames[themeId];
    if (names == null) return themeId;
    return DynamicLocalizationHelper.getText(names);
  }

  Future<void> _showThemePickerSheet() async {
    final textColor = _currentTheme.textColor;
    final selectedId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: _currentTheme.backgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, -4))],
        ),
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).padding.bottom + 20),
        child: SingleChildScrollView(
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: textColor.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              DynamicLocalizationHelper.getText({'tr': 'Tema seçin', 'en': 'Choose theme', 'ar': 'اختر السمة', 'id': 'Pilih tema', 'fr': 'Choisir le thème', 'zh': '选择主题', 'ja': 'テーマを選択', 'ru': 'Выберите тему', 'de': 'Design wählen',
              'ur': 'تھیم منتخب کریں',
              'bn': 'থিম বেছে নিন',
              'ms': 'Pilih tema',
              'fa': 'انتخاب پوسته',
              'sw': 'Chagua mandhari',
              'ha': 'Zaɓi jigo',
}),
              style: ThemeAtmosphere.titleStyle(
                _currentTheme,
                size: 20,
                weight: FontWeight.w700,
                text: DynamicLocalizationHelper.getText({'tr': 'Tema seçin', 'en': 'Choose theme', 'ar': 'اختر السمة', 'id': 'Pilih tema', 'fr': 'Choisir le thème', 'zh': '选择主题', 'ja': 'テーマを選択', 'ru': 'Выберите тему', 'de': 'Design wählen',
              'ur': 'تھیم منتخب کریں',
              'bn': 'থিম বেছে নিন',
              'ms': 'Pilih tema',
              'fa': 'انتخاب پوسته',
              'sw': 'Chagua mandhari',
              'ha': 'Zaɓi jigo',
}),
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
              children: [
                _buildThemeCardForSheet('calm', ctx),
                _buildThemeCardForSheet('cat', ctx),
                _buildThemeCardForSheet('ocean_blue', ctx),
                _buildThemeCardForSheet('emerald_green', ctx),
                _buildThemeCardForSheet('rose_pink', ctx),
                _buildThemeCardForSheet('pure_dark', ctx),
              ],
            ),
          ],
        ),
        ),
      ),
    );
    if (selectedId != null && mounted) _changeTheme(selectedId);
  }

  Widget _buildThemeCardForSheet(String themeId, BuildContext sheetContext) {
    final name = _getThemeDisplayName(themeId);
    final isSelected = _currentTheme.id == themeId;
    final theme = AppThemes.getThemeForMode(themeId, _isDarkMode);
    return GestureDetector(
      onTap: () => Navigator.of(sheetContext).pop(themeId),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.primaryColor.withValues(alpha: isSelected ? 0.35 : 0.15),
              blurRadius: isSelected ? 14 : 8,
              offset: const Offset(0, 4),
              spreadRadius: isSelected ? 1 : 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: ThemeAtmosphere.decoration(theme, sheetContext),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                      ),
                    ),
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ThemeAtmosphere.titleStyle(
                        theme,
                        size: 13,
                        weight: FontWeight.w600,
                        text: name,
                      ).copyWith(
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 4, offset: const Offset(0, 1))],
                      ),
                    ),
                  ),
                ),
                if (isSelected)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6, offset: const Offset(0, 2))],
                      ),
                      child: Icon(Icons.check_rounded, size: 18, color: theme.primaryColor),
                    ),
                  ),
                if (isSelected)
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.9), width: 2.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoalsSection() {
    final localizations = AppLocalizations(_currentLanguage);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CalmStyle.surface(_currentTheme),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CalmStyle.border(_currentTheme)),
      ),
      child: InkWell(
        key: const Key('settings-goals-entry'),
        onTap: _openGoals,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Icon(AppIcons.goals, color: _currentTheme.accentColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.goals,
                    style: GoogleFonts.notoSans(
                      color: _currentTheme.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localizations.feature_goals,
                    style: GoogleFonts.notoSans(
                      color: _currentTheme.textColor.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              AppIcons.chevron,
              color: _currentTheme.textColor.withValues(alpha: 0.6),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openGoals() async {
    final goals = await _settingsService.getGoals();
    final customZikrs = await _settingsService.getCustomZikrs();
    final editedDefaultZikrs = await _settingsService.getEditedDefaultZikrs();
    final defaultZikrs = [...DefaultZikrs.zikrs];
    for (final edited in editedDefaultZikrs) {
      final idx = defaultZikrs.indexWhere((z) => z.id == edited.id);
      if (idx != -1) {
        defaultZikrs[idx] = edited.copyWith(isEditable: true);
      }
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => GoalDialog(
        themeConfig: _currentTheme,
        localizations: AppLocalizations(_currentLanguage),
        currentGoals: goals,
        availableZikrs: [...defaultZikrs, ...customZikrs],
        currentLanguage: _currentLanguage,
        onGoalSet: (goal) async {
          await _settingsService.saveGoals(upsertActiveGoal(goals, goal));
          widget.onSettingsChanged?.call();
        },
      ),
    );
  }

  Widget _buildThemeSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CalmStyle.surface(_currentTheme),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CalmStyle.border(_currentTheme)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.localizations.theme,
            style: GoogleFonts.notoSans(
              color: _currentTheme.textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: _showThemePickerSheet,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: AppThemes.getThemeForMode(_currentTheme.id, _isDarkMode).backgroundGradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: _currentTheme.primaryColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: _currentTheme.id == 'pure_dark'
                        ? null
                        : Icon(AppIcons.theme, color: Colors.white.withValues(alpha: 0.9), size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getThemeDisplayName(_currentTheme.id),
                          style: GoogleFonts.notoSans(
                            color: _currentTheme.textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DynamicLocalizationHelper.getText({'tr': 'Dokunun ve tema seçin', 'en': 'Tap to choose theme', 'ar': 'انقر لاختيار السمة', 'id': 'Ketuk untuk memilih tema', 'fr': 'Appuyez pour choisir', 'zh': '点击选择主题', 'ja': 'タップしてテーマを選択', 'ru': 'Нажмите для выбора', 'de': 'Tippen zum Auswählen',
              'ur': 'تھیم منتخب کرنے کے لیے تھپتھپائیں',
              'bn': 'থিম বেছে নিতে ট্যাপ করুন',
              'ms': 'Ketik untuk pilih tema',
              'fa': 'برای انتخاب پوسته ضربه بزنید',
              'sw': 'Gusa ili kuchagua mandhari',
              'ha': 'Taɓa don zaɓar jigo',
}),
                          style: GoogleFonts.notoSans(color: _currentTheme.textColor.withValues(alpha: 0.65), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(AppIcons.chevron, color: _currentTheme.textColor.withValues(alpha: 0.6), size: 28),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            DynamicLocalizationHelper.getText({
              'tr': 'Görünüm',
              'en': 'Appearance',
              'ar': 'مظهر',
              'id': 'Tampilan',
              'ur': 'ظاہر',
              'ms': 'Penampilan',
              'fr': 'Apparence',
              'zh': '外观',
              'ja': '表示',
              'ru': 'Вид',
              'de': 'Darstellung',
              'bn': 'চেহারা',
              'fa': 'ظاهر',
              'sw': 'Mwonekano',
              'ha': 'Kamanni',
}),
            style: GoogleFonts.notoSans(
              color: _currentTheme.textColor.withValues(alpha: 0.85),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _buildThemeModeChip(
                'system',
                DynamicLocalizationHelper.getText({
                  'tr': 'Sistem',
                  'en': 'System',
                  'ar': 'النظام',
                  'id': 'Sistem',
                  'ur': 'سسٹم',
                  'bn': 'সিস্টেম',
                  'ms': 'Sistem',
                  'fa': 'سیستم',
                  'fr': 'Système',
                  'zh': '系统',
                  'ja': 'システム',
                  'ru': 'Система',
                  'de': 'System',
                  'sw': 'Mfumo',
                  'ha': 'Tsari',
                }),
              )),
              const SizedBox(width: 8),
              Expanded(child: _buildThemeModeChip(
                'light',
                DynamicLocalizationHelper.getText({
                  'tr': 'Açık',
                  'en': 'Light',
                  'ar': 'فاتح',
                  'id': 'Terang',
                  'ur': 'روشن',
                  'bn': 'হালকা',
                  'ms': 'Terang',
                  'fa': 'روشن',
                  'fr': 'Clair',
                  'zh': '浅色',
                  'ja': 'ライト',
                  'ru': 'Светлая',
                  'de': 'Hell',
                  'sw': 'Nuru',
                  'ha': 'Haske',
                }),
              )),
              const SizedBox(width: 8),
              Expanded(child: _buildThemeModeChip(
                'dark',
                DynamicLocalizationHelper.getText({
                  'tr': 'Koyu',
                  'en': 'Dark',
                  'ar': 'الوضع الداكن',
                  'id': 'Mode Gelap',
                  'ur': 'ڈارک موڈ',
                  'bn': 'ডার্ক মোড',
                  'ms': 'Mod Gelap',
                  'fa': 'حالت تیره',
                  'fr': 'Mode sombre',
                  'zh': '深色模式',
                  'ja': 'ダークモード',
                  'ru': 'Тёмный режим',
                  'de': 'Dunkelmodus',
                  'sw': 'Hali ya giza',
                  'ha': 'Yanayin duhu',
                }),
              )),
            ],
          ),
        ],
      ),
    );
  }


  static const Map<String, String> _languageNames = {
    'tr': '🇹🇷 Türkçe',
    'en': '🇬🇧 English',
    'ar': '🇸🇦 العربية',
    'id': '🇮🇩 Bahasa Indonesia',
    'ur': '🇵🇰 اردو',
    'bn': '🇧🇩 বাংলা',
    'ms': '🇲🇾 Bahasa Melayu',
    'fa': '🇮🇷 فارسی',
    'fr': '🇫🇷 Français',
    'zh': '🇨🇳 中文',
    'ja': '🇯🇵 日本語',
    'ru': '🇷🇺 Русский',
    'de': '🇩🇪 Deutsch',
    'sw': '🇰🇪 Swahili',
    'ha': '🇳🇬 Hausa',
  };

  Future<void> _showLanguagePickerSheet() async {
    final textColor = _currentTheme.textColor;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: ThemeAtmosphere.decoration(_currentTheme, ctx).copyWith(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, -4))],
        ),
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).padding.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: textColor.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.localizations.language,
              style: ThemeAtmosphere.titleStyle(
                _currentTheme,
                size: 20,
                weight: FontWeight.w700,
                text: widget.localizations.language,
              ),
            ),
            ThemeHeaderMotif(theme: _currentTheme),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildLanguageOption('tr', 'Türkçe', onTap: () { Navigator.pop(ctx); _changeLanguage('tr'); }),
                    _buildLanguageOption('en', 'English', onTap: () { Navigator.pop(ctx); _changeLanguage('en'); }),
                    _buildLanguageOption('ar', 'العربية', onTap: () { Navigator.pop(ctx); _changeLanguage('ar'); }),
                    _buildLanguageOption('id', 'Bahasa Indonesia', onTap: () { Navigator.pop(ctx); _changeLanguage('id'); }),
                    _buildLanguageOption('ur', 'اردو', onTap: () { Navigator.pop(ctx); _changeLanguage('ur'); }),
                    _buildLanguageOption('bn', 'বাংলা', onTap: () { Navigator.pop(ctx); _changeLanguage('bn'); }),
                    _buildLanguageOption('ms', 'Bahasa Melayu', onTap: () { Navigator.pop(ctx); _changeLanguage('ms'); }),
                    _buildLanguageOption('fa', 'فارسی', onTap: () { Navigator.pop(ctx); _changeLanguage('fa'); }),
                    _buildLanguageOption('fr', 'Français', onTap: () { Navigator.pop(ctx); _changeLanguage('fr'); }),
                    _buildLanguageOption('zh', '中文', onTap: () { Navigator.pop(ctx); _changeLanguage('zh'); }),
                    _buildLanguageOption('ja', '日本語', onTap: () { Navigator.pop(ctx); _changeLanguage('ja'); }),
                    _buildLanguageOption('ru', 'Русский', onTap: () { Navigator.pop(ctx); _changeLanguage('ru'); }),
                    _buildLanguageOption('de', 'Deutsch', onTap: () { Navigator.pop(ctx); _changeLanguage('de'); }),
                    _buildLanguageOption('sw', 'Swahili', onTap: () { Navigator.pop(ctx); _changeLanguage('sw'); }),
                    _buildLanguageOption('ha', 'Hausa', onTap: () { Navigator.pop(ctx); _changeLanguage('ha'); }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSection() {
    final currentName = _languageNames[_currentLanguage] ?? _currentLanguage;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CalmStyle.surface(_currentTheme),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CalmStyle.border(_currentTheme)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.localizations.language,
            style: GoogleFonts.notoSans(
              color: _currentTheme.textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: _showLanguagePickerSheet,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _currentTheme.textColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        _currentLanguage.toUpperCase(),
                        style: GoogleFonts.notoSans(
                          color: _currentTheme.textColor.withValues(alpha: 0.9),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentName,
                          style: GoogleFonts.notoSans(
                            color: _currentTheme.textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DynamicLocalizationHelper.getText({
                            'tr': 'Dokunun ve dil seçin',
                            'en': 'Tap to choose language',
                            'ar': 'انقر لاختيار اللغة',
                            'id': 'Ketuk untuk memilih bahasa',
                            'ur': 'زبان منتخب کرنے کے لیے دبائیں',
                            'ms': 'Ketuk untuk memilih bahasa',
                            'fr': 'Appuyez pour choisir la langue',
                            'zh': '点击选择语言',
                            'ja': 'タップして言語を選択',
                            'ru': 'Нажмите для выбора языка',
                            'de': 'Tippen zum Sprachwechsel',
                            'bn': 'ভাষা বেছে নিতে ট্যাপ করুন',
                            'fa': 'برای انتخاب زبان ضربه بزنید',
                            'sw': 'Gusa ili kuchagua lugha',
                            'ha': 'Taɓa don zaɓar harshe',
}),
                          style: GoogleFonts.notoSans(color: _currentTheme.textColor.withValues(alpha: 0.65), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(AppIcons.chevron, color: _currentTheme.textColor.withValues(alpha: 0.6), size: 28),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeModeChip(String mode, String label) {
    final isSelected = _themeModeSelection == mode;
    final textColor = _currentTheme.textColor;
    final borderColor = textColor.withValues(alpha: isSelected ? 0.9 : 0.4);
    return GestureDetector(
      onTap: () => _changeThemeMode(mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: textColor.withValues(alpha: isSelected ? 0.2 : 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.notoSans(
              color: textColor,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String code, String name, {VoidCallback? onTap}) {
    final isSelected = _currentLanguage == code;
    return GestureDetector(
      onTap: onTap ?? () => _changeLanguage(code),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? _currentTheme.accentColor.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: GoogleFonts.notoSans(
                  color: _currentTheme.textColor,
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              Icon(AppIcons.check, color: _currentTheme.accentColor, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CalmStyle.surface(_currentTheme),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CalmStyle.border(_currentTheme)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DynamicLocalizationHelper.getText({
              'tr': 'Bildirimler',
              'en': 'Notifications',
              'ar': 'الإشعارات',
              'id': 'Notifikasi',
              'ur': 'نوٹیفکیشنز',
              'ms': 'Pemberitahuan',
              'fa': 'اعلان‌ها',
              'zh': '通知',
              'ja': '通知',
              'ru': 'Уведомления',
              'de': 'Benachrichtigungen',
              'bn': 'বিজ্ঞপ্তি',
              'fr': 'Notifications',
              'sw': 'Arifa',
              'ha': 'Sanarwa',
}),
            style: GoogleFonts.notoSans(
              color: _currentTheme.textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'Hatırlatıcılar',
                'en': 'Reminders',
                'ar': 'التذكيرات',
                'id': 'Pengingat',
                'ur': 'یاد دہانیاں',
                'ms': 'Peringatan',
                'fa': 'یادآورها',
                'zh': '提醒',
                'ja': 'リマインダー',
                'ru': 'Напоминания',
                'de': 'Erinnerungen',
                'bn': 'স্মারক',
                'fr': 'Rappels',
                'sw': 'Vikumbusho',
                'ha': 'Tunatarwa',
}),
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor,
              ),
            ),
            subtitle: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'Zikir hatırlatıcıları',
                'en': 'Dhikr reminders',
                'ar': 'تذكيرات الذكر',
                'id': 'Pengingat Dhikr',
                'ur': 'ذکر یاد دہانیاں',
                'ms': 'Peringatan Zikir',
                'fa': 'یادآور ذکر',
                'zh': '赞念提醒',
                'ja': 'ズィクルリマインダー',
                'ru': 'Напоминания о зикре',
                'de': 'Dhikr-Erinnerungen',
                'bn': 'জিকির স্মারক',
                'fr': 'Rappels de dhikr',
                'sw': 'Vikumbusho vya dhikr',
                'ha': 'Tunatarwar zikiri',
}),
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            value: _isReminderEnabled,
            onChanged: (value) async {
              setState(() {
                _isReminderEnabled = value;
              });
              await _settingsService.saveReminderEnabled(value);

              if (!value) {
                // Kullanıcı kapattıysa, daha önce planlanmış bildirimleri iptal et.
                await _notificationService.cancelReminderNotifications();
              } else {
                // Açıldığında bildirimleri hemen planla; aksi halde uygulama
                // yeniden başlatılana veya "Hatırlatıcı Ayarla" diyaloğundan
                // kaydedilene kadar hiçbir bildirim planlanmıyordu.
                final days = await _settingsService.getNotificationDays();
                if (days.isNotEmpty) {
                  final morningTime = await _settingsService.getMorningNotificationTime();
                  final eveningTime = await _settingsService.getEveningNotificationTime();
                  final morningEnabled = await _settingsService.getMorningNotificationEnabled();
                  final eveningEnabled = await _settingsService.getEveningNotificationEnabled();
                  await _notificationService.requestExactAlarmsPermission();
                  await _notificationService.scheduleReminderNotifications(
                    selectedDays: days,
                    morningTime: morningTime,
                    eveningTime: eveningTime,
                    morningEnabled: morningEnabled,
                    eveningEnabled: eveningEnabled,
                  );
                }
              }
            },
            activeThumbColor: _currentTheme.accentColor,
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: Icon(AppIcons.schedule, color: _currentTheme.accentColor, size: 22),
            title: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'Hatırlatıcı Ayarla',
                'en': 'Set Reminder',
                'ar': 'تعيين تذكير',
                'id': 'Atur Pengingat',
                'ur': 'یاد دہانی ترتیب دیں',
                'ms': 'Tetapkan Peringatan',
                'fa': 'تنظیم یادآور',
                'zh': '设置提醒',
                'ja': 'リマインダー設定',
                'ru': 'Установить напоминание',
                'de': 'Erinnerung festlegen',
                'bn': 'স্মারক সেট করুন',
                'fr': 'Définir un rappel',
                'sw': 'Weka kikumbusho',
                'ha': 'Saita tunatarwa',
}),
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor,
                fontSize: 15,
              ),
            ),
            subtitle: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'Saat ve gün seçerek hatırlatıcı ekleyin',
                'en': 'Add reminder by choosing time and days',
                'ar': 'أضف تذكيراً باختيار الوقت والأيام',
                'id': 'Tambah pengingat dengan memilih waktu dan hari',
                'ur': 'وقت اور دن منتخب کرکے یاد دہانی شامل کریں',
                'bn': 'সময় ও দিন নির্বাচন করে অনুস্মারক যোগ করুন',
                'ms': 'Tambah peringatan dengan memilih masa dan hari',
                'fa': 'با انتخاب زمان و روزها یادآور اضافه کنید',
                'fr': 'Ajouter un rappel en choisissant l\'heure et les jours',
                'zh': '选择时间和星期添加提醒',
                'ja': '時間と曜日を選んでリマインダーを追加',
                'ru': 'Добавить напоминание, выбрав время и дни',
                'de': 'Erinnerung mit Zeit und Tagen hinzufügen',
                'sw': 'Ongeza kikumbusho kwa kuchagua saa na siku',
                'ha': 'Ƙara tunatarwa ta zaɓar lokaci da kwanaki',
              }),
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            trailing: Icon(AppIcons.chevron, color: _currentTheme.textColor.withValues(alpha: 0.6)),
            onTap: () async {
              await _loadSettings();
              if (!mounted) return;
              showDialog(
                context: context,
                builder: (context) => NotificationSettingsDialog(
                  themeConfig: _currentTheme,
                  localizations: widget.localizations,
                ),
              ).then((_) => _loadSettings());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSoundSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CalmStyle.surface(_currentTheme),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CalmStyle.border(_currentTheme)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.localizations.soundVibration,
            style: GoogleFonts.notoSans(
              color: _currentTheme.textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: Text(
              widget.localizations.vibration,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor,
              ),
            ),
            subtitle: Text(
              widget.localizations.vibrateWhileCounting,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            value: _isVibrationOn,
            onChanged: (value) {
              setState(() {
                _isVibrationOn = value;
              });
              _settingsService.saveVibration(value);
            },
            activeThumbColor: _currentTheme.accentColor,
          ),
          SwitchListTile(
            title: Text(
              widget.localizations.sound,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor,
              ),
            ),
            subtitle: Text(
              widget.localizations.soundWhileCounting,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            value: _isSoundOn,
            onChanged: (value) {
              setState(() {
                _isSoundOn = value;
              });
              _settingsService.saveSound(value);
            },
            activeThumbColor: _currentTheme.accentColor,
          ),
          SwitchListTile(
            title: Text(
              widget.localizations.confettiEffect,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor,
              ),
            ),
            subtitle: Text(
              widget.localizations.confettiEffectDescription,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            value: _isConfettiOn,
            onChanged: (value) {
              setState(() {
                _isConfettiOn = value;
              });
              _settingsService.saveConfetti(value);
            },
            activeThumbColor: _currentTheme.accentColor,
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CalmStyle.surface(_currentTheme),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CalmStyle.border(_currentTheme)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.localizations.advanced,
            style: GoogleFonts.notoSans(
              color: _currentTheme.textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: Text(
              widget.localizations.textToSpeech,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor,
              ),
            ),
            subtitle: Text(
              widget.localizations.readDhikrTextsAloud,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            value: _isTtsOn,
            onChanged: (value) {
              setState(() {
                _isTtsOn = value;
              });
              _ttsService.setEnabled(value);
            },
            activeThumbColor: _currentTheme.accentColor,
          ),
          SwitchListTile(
            title: Text(
              widget.localizations.leaderboard,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor,
              ),
            ),
            subtitle: Text(
              widget.localizations.showLeaderboard,
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            value: _isLeaderboardEnabled,
            onChanged: (value) {
              if (value) {
                _showLeaderboardOptInDialog();
              } else {
                setState(() => _isLeaderboardEnabled = false);
                // Mark an existing cloud row before the local sharing flag is cleared.
                unawaited(() async {
                  await CloudProfileFlag.markCreatedIfSharingOn();
                  await _settingsService.saveShowInLeaderboard(false);
                  try {
                    await _supabaseService.setLeaderboardVisibility(
                      widget.currentUserId,
                      false,
                    );
                  } catch (_) {}
                }());
              }
            },
            activeThumbColor: _currentTheme.accentColor,
          ),
          ListTile(
            leading: Icon(AppIcons.share, color: _currentTheme.accentColor),
            title: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'Kazanımları paylaş',
                'en': 'Share your progress',
                'ar': 'شارك تقدمك',
                'id': 'Bagikan progres Anda',
                'ur': 'اپنی پیشرفت شیئر کریں',
                'fa': 'پیشرفت خود را به اشتراک بگذارید',
                'fr': 'Partager votre progression',
                'zh': '分享您的进度',
                'ja': '進捗を共有',
                'ru': 'Поделиться прогрессом',
                'de': 'Fortschritt teilen',
                'bn': 'অগ্রগতি শেয়ার করুন',
                'ms': 'Kongsi kemajuan anda',
                'sw': 'Shiriki maendeleo yako',
                'ha': 'Raba ci gabanka',
}),
              style: GoogleFonts.notoSans(color: _currentTheme.textColor),
            ),
            subtitle: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'Kupaları ve zikir sayınızı WhatsApp, sosyal medya vb. ile paylaşın',
                'en': 'Share your cups and zikr count via WhatsApp, social media, etc.',
                'ar': 'شارك كؤوسك وعدد أذكارك عبر واتساب أو وسائل التواصل.',
                'id': 'Bagikan piala dan jumlah zikir melalui WhatsApp, media sosial, dll.',
                'fr': 'Partagez vos coupes et votre nombre de dhikr via WhatsApp, réseaux sociaux, etc.',
                'zh': '通过 WhatsApp、社交媒体等分享您的奖杯和赞念数。',
                'ja': 'WhatsAppやSNSでカップとジクル数を共有。',
                'ru': 'Поделитесь кубками и счётчиком зикров через WhatsApp, соцсети и т.д.',
                'de': 'Pokale und Dhikr-Anzahl über WhatsApp, soziale Medien usw. teilen.',
                'ur': 'اپنے کپ اور ذکر کی تعداد واٹس ایپ، سوشل میڈیا وغیرہ سے شیئر کریں',
                'bn': 'আপনার কাপ ও জিকির সংখ্যা WhatsApp, সামাজিক মাধ্যম ইত্যাদিতে শেয়ার করুন',
                'ms': 'Kongsi piala dan kiraan zikir anda melalui WhatsApp, media sosial, dll.',
                'fa': 'جام‌ها و تعداد ذکر خود را از طریق واتساپ، شبکه‌های اجتماعی و غیره به اشتراک بگذارید',
                'sw': 'Shiriki vikombe na idadi ya dhikr kupitia WhatsApp, mitandao ya kijamii, n.k.',
                'ha': 'Raba kofuna da adadin zikirinka ta WhatsApp, kafofin sada zumunta, da sauransu.',
}),
              style: GoogleFonts.notoSans(
                color: _currentTheme.textColor.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
            onTap: _shareProgress,
          ),
        ],
      ),
    );
  }

  Future<void> _shareProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final totalZikrs = prefs.getInt('total_zikrs_${widget.currentUserId}') ?? 0;
    int cups = 0;
    for (final key in ['bronze_kupa_unlocked', 'silver_kupa_unlocked', 'gold_kupa_unlocked', 'diamond_kupa_unlocked', 'platinum_kupa_unlocked']) {
      if (prefs.getBool('${key}_${widget.currentUserId}') ?? false) cups++;
    }
    final msg = ProgressShare.build(
      language: _currentLanguage,
      cups: cups,
      totalZikrs: totalZikrs,
      dailyWarriorUnlockedToday: DailyWarriorTrophy.isUnlockedToday(
        prefs: prefs,
        userId: widget.currentUserId,
      ),
    );
    await Share.share(msg);
  }

  String _getThemeName(ThemeConfig theme) {
    switch (_currentLanguage) {
      case 'tr':
        return theme.nameTr;
      case 'en':
        return theme.nameEn;
      case 'ar':
        return theme.nameAr;
      case 'id':
        return theme.nameId;
      case 'ur':
        return theme.nameUr;
      case 'bn':
        return theme.nameBn;
      case 'ms':
        return theme.nameMs;
      case 'fa':
        return theme.nameFa;
      case 'fr':
        return theme.nameFr;
      case 'zh':
        return theme.nameZh;
      case 'ja':
        return theme.nameJa;
      case 'ru':
        return theme.nameRu;
      case 'de':
        return theme.nameDe;
      case 'sw':
        return theme.nameSw;
      case 'ha':
        return theme.nameHa;
      default:
        return theme.nameTr;
    }
  }

  void _changeTheme(String themeId) async {
    setState(() {
      _currentTheme = AppThemes.getTheme(themeId);
    });
    await _settingsService.saveTheme(themeId);

    // Ana sayfaya geri dön; HomePage zaten bu route'un .then() callback'inde
    // _loadSettings() çağırıp temayı güncelliyor. Tüm HomePage'i (AdMob, TTS,
    // Supabase init dahil) sıfırdan yeniden kurmaya gerek yok — bu, tema
    // değişiminde gözlemlenen donmanın sebebiydi.
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _changeThemeMode(String mode) async {
    setState(() {
      _themeModeSelection = mode;
    });
    await _settingsService.saveThemeMode(mode);
    // MyApp ThemeMode güncellemesi (Dark seçili kalır)
    widget.onThemeModeChanged?.call(mode);
    if (mounted) {
      Navigator.of(context).pop(context);
    }
  }

  void _changeLanguage(String language) async {
    try {
      appLog('🔄 _changeLanguage started with: $language');
      appLog('🔄 Current _currentLanguage before change: $_currentLanguage');
      
      // Önce SharedPreferences'e kaydet
      await _settingsService.saveLanguage(language);
      
      // Dynamic localization helper'ı güncelle
      await DynamicLocalizationHelper.setLanguage(language);
      
      setState(() {
        _currentLanguage = language;
      });

      // Üst widget (MyApp) dil güncellemesini alsın ki MaterialApp locale değişsin
      widget.onLanguageChanged?.call(language);

      appLog('🌐 Language changed to: $language');

      // Ana sayfaya geri dön ve uygulamayı tamamen yenile
      if (mounted) {
        // Loading indicator göster - basit versiyon
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            backgroundColor: _currentTheme.primaryColor,
            content: Row(
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(_currentTheme.accentColor),
                ),
                const SizedBox(width: 16),
                Text(
                  DynamicLocalizationHelper.getText({
                    'tr': 'Yükleniyor...',
                    'en': 'Loading...',
                    'ar': 'جاري التحميل...',
                    'id': 'Memuat...',
                    'ur': 'لوڈ ہو رہا ہے...',
                    'bn': 'লোড হচ্ছে...',
                    'ms': 'Memuat...',
                    'fa': 'در حال بارگذاری...',
                    'fr': 'Chargement...',
                    'zh': '加载中...',
                    'ja': '読み込み中...',
                    'ru': 'Загрузка...',
                    'de': 'Laden...',
                    'sw': 'Inapakia...',
                    'ha': 'Ana lodawa...',
                  }),
                  style: TextStyle(color: _currentTheme.textColor),
                ),
              ],
            ),
          ),
        );
        
        // Daha uzun bekleme - kırmızı ekranı azaltmak için
        await Future.delayed(const Duration(milliseconds: 800));
        
        // Dialog kapat
        if (mounted) Navigator.pop(context);
        
        Navigator.of(context).popUntil((route) => route.isFirst);
        
        // Tamamen yeni bir HomePage oluştur - force refresh
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => home.HomePage(
              onThemeModeChanged: (themeMode) {
                // Tema değişikliği burada işlenebilir
              },
              onLanguageChanged: (language) {
                // Dil değişimini callback olarak al
                appLog('🔄 HomePage language callback received: $language');
              },
            ),
          ),
        );
      }
      
      appLog('🔄 Navigation completed - app should restart with new language');
    } catch (e) {
      appLog('❌ Error during language change: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'Dil değiştirme hatası: $e',
                'en': 'Language change error: $e',
                'ar': 'خطأ في تغيير اللغة: $e',
                'id': 'Kesalahan mengubah bahasa: $e',
                'ur': 'زبان تبدیل کرنے میں خرابی: $e',
                'bn': 'ভাষা পরিবর্তন ত্রুটি: $e',
                'ms': 'Ralah menukar bahasa: $e',
                'fa': 'خطا در تغییر زبان: $e',
                'fr': 'Erreur de changement de langue: $e',
                'zh': '语言切换错误: $e',
                'ja': '言語変更エラー: $e',
                'ru': 'Ошибка смены языка: $e',
                'de': 'Sprachwechsel fehler: $e',
                'sw': 'Kosa la kubadilisha lugha: $e',
                'ha': 'Kuskure a canza harshe: $e',
              }),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showLeaderboardOptInDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _currentTheme.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          DynamicLocalizationHelper.getText({
            'tr': 'Liderlik tablosunda paylaş',
            'en': 'Share on leaderboard',
            'ar': 'المشاركة في لوحة المتصدرين',
            'id': 'Bagikan di papan peringkat',
            'ur': 'لیڈر بورڈ پر شیئر کریں',
            'fa': 'اشتراک در جدول امتیازات',
            'fr': 'Partager sur le classement',
            'zh': '在排行榜上分享',
            'ja': 'リーダーボードで共有',
            'ru': 'Поделиться в таблице лидеров',
            'de': 'In Bestenliste teilen',
            'bn': 'লিডারবোর্ডে শেয়ার করুন',
            'ms': 'Kongsi di papan pendahulu',
            'sw': 'Shiriki kwenye orodha ya wanaoongoza',
            'ha': 'Raba a jerin jagorori',
}),
          style: GoogleFonts.notoSans(color: _currentTheme.textColor, fontWeight: FontWeight.bold),
        ),
        content: Text(
          DynamicLocalizationHelper.getText({
            'tr': 'Açtığınızda zikir sayınız, size verilen sevimli bir takma adla herkese açık liderlik tablosunda görünür. Gerçek adınız istenmez. İstediğiniz zaman ayarlardan kapatabilirsiniz.',
            'en': 'When enabled, your zikr count appears on the public leaderboard with a generated cute nickname. You are not asked for a real name. You can turn this off anytime in settings.',
            'ar': 'عند التفعيل، يظهر عدد أذكارك في لوحة المتصدرين العامة مع لقب لطيف يتم إنشاؤه تلقائيًا. لن يُطلب منك اسم حقيقي. يمكنك إيقاف ذلك في أي وقت من الإعدادات.',
            'id': 'Saat diaktifkan, jumlah zikir Anda muncul di papan peringkat umum dengan nama panggilan lucu yang dibuat otomatis. Nama asli tidak diminta. Anda dapat mematikan ini kapan saja di pengaturan.',
            'ur': 'فعال کرنے پر آپ کے ذکر کی تعداد ایک خودکار پیارے عرفی نام کے ساتھ عوامی لیڈر بورڈ پر دکھائی دے گی۔ اصل نام نہیں پوچھا جائے گا۔ آپ کسی بھی وقت ترتیبات سے بند کر سکتے ہیں۔',
            'fa': 'با فعال‌سازی، تعداد اذکار شما با یک نام مستعار بامزه ساخته‌شده در جدول امتیازات عمومی نمایش داده می‌شود. نام واقعی پرسیده نمی‌شود. هر زمان از تنظیمات می‌توانید غیرفعال کنید.',
            'fr': 'Une fois activé, votre nombre de dhikrs apparaît sur le classement public avec un surnom mignon généré. Aucun vrai nom n’est demandé. Vous pouvez le désactiver à tout moment dans les paramètres.',
            'zh': '开启后，您的赞念数会以自动生成的可爱昵称显示在公开排行榜上。不会询问真实姓名。您可随时在设置中关闭。',
            'ja': '有効にすると、ジクル数が自動生成のかわいいニックネームで公開リーダーボードに表示されます。本名は求めません。設定でいつでもオフにできます。',
            'ru': 'При включении ваш счётчик зикров появится в общей таблице лидеров с автоматически созданным милым ником. Настоящее имя не запрашивается. Вы можете отключить это в настройках в любой момент.',
            'de': 'Wenn aktiviert, erscheint Ihre Dhikr-Anzahl mit einem erzeugten niedlichen Spitznamen in der öffentlichen Bestenliste. Ein echter Name wird nicht verlangt. Sie können dies jederzeit in den Einstellungen deaktivieren.',
            'bn': 'চালু করলে আপনার জিকির সংখ্যা একটি তৈরি করা মিষ্টি ডাকনামসহ প্রকাশ্য লিডারবোর্ডে দেখাবে। আসল নাম চাওয়া হয় না। সেটিংস থেকে যেকোনো সময় বন্ধ করতে পারেন।',
            'ms': 'Apabila dihidupkan, kiraan zikir anda muncul di papan pendahulu awam dengan nama samaran comel yang dijana. Nama sebenar tidak diminta. Anda boleh mematikannya bila-bila masa dalam tetapan.',
            'sw': 'Ikiwashwa, idadi yako ya dhikr itaonekana kwenye orodha ya umma kwa jina la utani zuri lililotengenezwa. Jina halisi haliulizwi. Unaweza kuizima wakati wowote kwenye mipangilio.',
            'ha': 'Idan aka kunna, adadin zikirinka zai bayyana a jerin jagorori na jama\'a da laqabi mai dadi da aka kirkira. Ba a neman ainihin suna. Za ka iya kashe shi a kowane lokaci a saituna.',
}),
          style: GoogleFonts.notoSans(color: _currentTheme.textColor.withValues(alpha: 0.9), fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'İptal',
                'en': 'Cancel',
                'ar': 'إلغاء',
                'id': 'Batal',
                'ur': 'منسوخ',
                'fa': 'انصراف',
                'fr': 'Annuler',
                'zh': '取消',
                'ja': 'キャンセル',
                'ru': 'Отмена',
                'de': 'Abbrechen',
                'bn': 'বাতিল',
                'ms': 'Batal',
                'sw': 'Ghairi',
                'ha': 'Soke',
}),
              style: TextStyle(color: _currentTheme.textColor.withValues(alpha: 0.8)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              setState(() => _isLeaderboardEnabled = true);
              await _settingsService.saveShowInLeaderboard(true);
              await LeaderboardIdentity.assignOnOptIn(
                userId: widget.currentUserId,
                storage: SecureStorageService.instance,
              );
              await _pushCurrentStatsToLeaderboard();
              try {
                await _supabaseService.setLeaderboardVisibility(
                  widget.currentUserId,
                  true,
                );
              } catch (_) {}
            },
            child: Text(
              DynamicLocalizationHelper.getText({
                'tr': 'Paylaş',
                'en': 'Share',
                'ar': 'مشاركة',
                'id': 'Bagikan',
                'ur': 'شیئر کریں',
                'fa': 'اشتراک',
                'fr': 'Partager',
                'zh': '分享',
                'ja': '共有',
                'ru': 'Поделиться',
                'de': 'Teilen',
                'bn': 'শেয়ার',
                'ms': 'Kongsi',
                'sw': 'Shiriki',
                'ha': 'Raba',
}),
              style: TextStyle(color: _currentTheme.accentColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pushCurrentStatsToLeaderboard() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final totalZikrs = prefs.getInt('total_zikrs_${widget.currentUserId}') ?? 0;
      final dailyCount = await _settingsService.getDailyCount(DateTime.now());
      final weeklyCount = await _settingsService.getWeeklyCount();
      final monthlyCount = await _settingsService.getMonthlyCount();

      final storage = SecureStorageService.instance;
      final username = await LeaderboardIdentity.ensureOpaqueUsername(
        userId: widget.currentUserId,
        storage: storage,
      );
      final displayName = await storage.readWithMigration(
            secureKey: 'display_name_${widget.currentUserId}',
            legacyPrefsKey: 'display_name_${widget.currentUserId}',
          ) ??
          await LeaderboardIdentity.assignOnOptIn(
            userId: widget.currentUserId,
            storage: storage,
          );
      final now = DateTime.now();
      await _supabaseService.updateUserProfile(
        UserProfile(
          userId: widget.currentUserId,
          username: username,
          displayName: displayName,
          totalZikrs: totalZikrs,
          lastZikrDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _supabaseService.updateUserZikrCount(
        widget.currentUserId,
        totalZikrs,
        updateLeaderboard: true,
        dailyCount: dailyCount,
        weeklyCount: weeklyCount,
        monthlyCount: monthlyCount,
      );
    } catch (e) {
      appLog('Error pushing current stats to leaderboard: $e');
    }
  }

  Widget _buildMoreSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CalmStyle.surface(_currentTheme),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CalmStyle.border(_currentTheme)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DynamicLocalizationHelper.getText({
              'tr': 'Daha Fazla',
              'en': 'More',
              'ar': 'المزيد',
              'id': 'Lebih Lanjut',
              'ur': 'مزید',
              'bn': 'আরও',
              'ms': 'Lagi',
              'fa': 'بیشتر',
              'fr': 'Plus',
              'zh': '更多',
              'ja': 'もっと見る',
              'ru': 'Ещё',
              'de': 'Mehr',
              'sw': 'Zaidi',
              'ha': 'Sabo',
            }),
            style: GoogleFonts.notoSans(
              color: _currentTheme.textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildMoreTile(
            DynamicLocalizationHelper.getText({
              'tr': 'Hakkında',
              'en': 'About',
              'ar': 'حول',
              'id': 'Tentang',
              'ur': 'کے بارے میں',
              'bn': 'সম্পর্কে',
              'ms': 'Mengenai',
              'fa': 'درباره',
              'fr': 'À propos',
              'zh': '关于',
              'ja': 'について',
              'ru': 'О приложении',
              'de': 'Über',
              'sw': 'Kuhusu',
              'ha': 'Game da',
            }),
            AppIcons.about,
            () => _openAbout(),
          ),
          _buildMoreTile(
            DynamicLocalizationHelper.getText({
              'tr': 'Bize Ulaşın',
              'en': 'Contact Us',
              'ar': 'تواصل معنا',
              'id': 'Hubungi Kami',
              'ur': 'ہم سے رابطہ کریں',
              'bn': 'আমাদের সাথে যোগাযোগ করুন',
              'ms': 'Hubungi Kami',
              'fa': 'با ما تماس بگیرید',
              'fr': 'Nous contacter',
              'zh': '联系我们',
              'ja': 'お問い合わせ',
              'ru': 'Связаться с нами',
              'de': 'Kontakt',
              'sw': 'Wasiliana Nasi',
              'ha': 'Tuntube Mu',
            }),
            AppIcons.support,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SupportScreenNew(
                  themeConfig: _currentTheme,
                  localizations: widget.localizations,
                ),
              ),
            ),
          ),
          _buildMoreTile(
            DynamicLocalizationHelper.getText({
              'tr': 'İçe/Dışa Aktar',
              'en': 'Import/Export',
              'ar': 'استيراد/تصدير',
              'id': 'Impor/Ekspor',
              'ur': 'درآمد/برآمد',
              'bn': 'আমদানি/রপ্তানি',
              'ms': 'Import/Eksport',
              'fa': 'وارد/صادر',
              'fr': 'Importer/Exporter',
              'zh': '导入/导出',
              'ja': 'インポート/エクスポート',
              'ru': 'Импорт/Экспорт',
              'de': 'Importieren/Exportieren',
              'sw': 'Uagizaji/Utoaji',
              'ha': 'Fito/Fito',
            }),
            AppIcons.importExport,
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ImportExportScreen(
                  themeConfig: _currentTheme,
                  localizations: widget.localizations,
                  currentUserId: widget.currentUserId,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAbout() async {
    final version = await currentAppVersion();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AboutScreenNew(
          themeConfig: _currentTheme,
          localizations: widget.localizations,
          appVersion: version,
        ),
      ),
    );
  }

  Widget _buildMoreTile(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              icon,
              color: _currentTheme.accentColor,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.notoSans(
                  color: _currentTheme.textColor,
                  fontSize: 16,
                ),
              ),
            ),
            Icon(
              AppIcons.chevron,
              color: _currentTheme.textColor.withValues(alpha: 0.6),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}  

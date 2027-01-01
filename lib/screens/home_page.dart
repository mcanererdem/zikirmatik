import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import '../models/theme_model.dart';
import '../models/zikr_model.dart';
import '../models/user_profile_model.dart';
import '../models/goal_model.dart';
import '../utils/localizations.dart';
import '../utils/dynamic_localization_helper.dart';
import '../utils/language_utils.dart';
import '../utils/trophy_assets.dart';
import '../widgets/progress_ring.dart';
import '../ui/app_icons.dart';
import '../services/settings_service.dart';
import '../services/audio_manager.dart';
import '../services/counter_logic.dart';
import '../services/feedback_manager.dart';
import '../services/tts_service.dart';
import '../services/supabase_service.dart';
import '../services/widget_service.dart';
import '../services/secure_storage_service.dart';
import '../widgets/zikr_selection_dialog.dart';
import '../widgets/add_zikr_dialog.dart';
import '../widgets/edit_zikr_dialog.dart';
import '../widgets/success_dialog.dart';
import '../widgets/target_dialog.dart';
import '../widgets/goal_dialog.dart';
import '../widgets/confetti_animation.dart';
import '../utils/dialog_manager.dart';
import '../utils/daily_count_keys.dart';
import '../utils/count_cycle.dart';
import '../utils/zikr_count_limit.dart';
import '../screens/statistics_screen_new.dart';
import '../screens/kupa_screen_new.dart';
import '../screens/leaderboard_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';

class HomePage extends StatefulWidget {
  final Function(ThemeMode)? onThemeModeChanged;
  final Function(String)? onLanguageChanged;
  
  const HomePage({super.key, this.onThemeModeChanged, this.onLanguageChanged});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin, WidgetsBindingObserver {
  int _counter = 0;
  int _target = 33;
  bool _isVibrationOn = true;
  bool _isSoundOn = true;
  bool _isConfettiOn = true;
  bool _isReminderEnabled = false;
  bool _showConfetti = false;
  bool _catAwake = false;
  final double _fontSize = 1.0; // Sabit font boyutu

  late AnimationController _buttonAnimationController;
  late AnimationController _counterAnimationController;
  late AnimationController _neonAnimationController;
  late AnimationController _catCelebrateController;
  // Batch sync için timer
  Timer? _batchSyncTimer;
  Timer? _catSleepTimer;
  late Animation<double> _buttonScaleAnimation;
  late Animation<double> _counterScaleAnimation;
  late Animation<double> _catHopAnimation;

  final SettingsService _settingsService = SettingsService();
  final CounterLogic _counterLogic = CounterLogic();
  final AudioManager _audioManager = AudioManager();
  final FeedbackManager _feedbackManager = FeedbackManager();
  final SupabaseService _supabaseService = SupabaseService();
  final SecureStorageService _secureStorageService = SecureStorageService.instance;
  
  final List<ZikrModel> _defaultZikrs = DefaultZikrs.zikrs;
  List<ZikrModel> _customZikrs = [];
  ZikrModel? _selectedZikr;
  
  ThemeConfig _currentTheme = AppThemes.getTheme('calm');
  String _currentLanguage = 'en';
  String _currentUserId = 'user_${DateTime.now().millisecondsSinceEpoch}';
  String? _profileDisplayName; // Profil/görünen ad (header'da gösterilecek)
  late AppLocalizations _localizations;
  List<Goal> _goals = [];
  Map<String, dynamic>? _lastStreakInfo;
  bool _isTtsOn = false;
  bool _settingsReady = false;
  final TtsService _ttsService = TtsService();

  // Kupa/rozet önbelleği: her dokunuşta FutureBuilder ile SharedPreferences okumamak için.
  Map<String, bool> _unlockedCups = const {};
  String? _highestCup;

  // Zikir butonu metin stili önbelleği (tema/dil/font boyutu değişmedikçe yeniden hesaplanmaz).
  TextStyle? _zikrButtonTextStyle;
  String? _zikrButtonStyleKey;

  BoxDecoration? _cachedBackgroundDecoration;
  ThemeConfig? _cachedBackgroundTheme;

  BoxDecoration _buildBackgroundDecoration(BuildContext context) {
    if (identical(_cachedBackgroundTheme, _currentTheme) && _cachedBackgroundDecoration != null) {
      return _cachedBackgroundDecoration!;
    }
    final isLightTheme = _currentTheme.textColor.computeLuminance() < 0.5;
    final generatedAsset = isLightTheme
        ? 'assets/generated/backgrounds/app_bg_light.png'
        : 'assets/generated/backgrounds/app_bg_dark.png';
    final fallbackAsset = isLightTheme
        ? 'assets/backgrounds/light_bg.png'
        : 'assets/backgrounds/dark_bg.png';

    // Theme'in opsiyonel asset override'ı varsa onu, yoksa generated default'ı kullanalım.
    final themeAsset = isLightTheme
        ? _currentTheme.lightBackgroundAsset
        : _currentTheme.darkBackgroundAsset;
    final asset = themeAsset ?? generatedAsset ?? fallbackAsset;
    final usePhotoBackground =
        _currentTheme.id != 'calm' && _currentTheme.id != 'cat';

    // Arka plan görselleri kaynakta çok yüksek çözünürlükte (ör. 1376x3072, 7MB);
    // tam çözünürlükte decode etmek her tema/mod değişiminde UI thread'i donduruyordu.
    // Ekran genişliğine göre decode boyutunu sınırla.
    final screenWidthPx = (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context)).round();
    final decoration = BoxDecoration(
      gradient: _currentTheme.backgroundGradient,
      image: usePhotoBackground
          ? DecorationImage(
              image: ResizeImage(AssetImage(asset), width: screenWidthPx),
              fit: BoxFit.cover,
              opacity: 0.18,
            )
          : null,
    );
    _cachedBackgroundTheme = _currentTheme;
    _cachedBackgroundDecoration = decoration;
    return decoration;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    debugPrint('🏠 HomePage initState called');
    // Dynamic localization helper'ı başlat
    DynamicLocalizationHelper.initialize();
    
    // _localizations'ı başlangıçta başlat
    _localizations = AppLocalizations('en');
    
    // Supabase'i başlat (dart-define yoksa uygulama çökmemeli).
    unawaited(
      _supabaseService.initialize().catchError((e) {
        debugPrint('Supabase initialize skipped: $e');
      }),
    );
    
    _loadSettings();
    _initializeTts();
    _audioManager.initialize();
    
    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 80),
      vsync: this,
    );
    
    _buttonScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _counterAnimationController = AnimationController(
      duration: const Duration(milliseconds: 50),
      vsync: this,
    );
    
    _counterScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _counterAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _catCelebrateController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _catHopAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: -8), weight: 45),
      TweenSequenceItem(tween: Tween<double>(begin: -8, end: 0), weight: 55),
    ]).animate(
      CurvedAnimation(parent: _catCelebrateController, curve: Curves.easeOut),
    );

    _neonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
  }

  Future<void> _generateUserId() async {
    _currentUserId = await WidgetService.ensureUserId();
    debugPrint('👤 Local user ID ready: $_currentUserId');
  }

  Future<void> _loadSettings() async {
    debugPrint('🔄 Loading settings...');
    try {
    await _generateUserId();
    // Widget sync is best-effort. A missing plugin or a thrown channel error
    // must not abort the rest of settings load (count, theme, language).
    try {
      await WidgetService.syncWidgetCounter();
    } catch (e) {
      debugPrint('Widget counter sync skipped during settings load: $e');
    }

    // Goals sırayla okunmalı (cleanExpiredGoals'tan önce), ama diğer
    // bağımsız okumalarla paralel çalışabilir.
    Future<List<Goal>> loadGoals() async {
      final goals = await _settingsService.getGoals();
      await _settingsService.cleanExpiredGoals();
      return goals;
    }

    final results = await Future.wait<dynamic>([
      _settingsService.getTheme(),
      _settingsService.getLanguage(),
      _settingsService.getVibration(),
      _settingsService.getSound(),
      _settingsService.getConfetti(),
      _settingsService.getTtsEnabled(),
      _settingsService.getCustomZikrs(),
      _settingsService.getEditedDefaultZikrs(),
      _settingsService.getSelectedZikr(),
      _settingsService.getCurrentCount(),
      _settingsService.getReminderEnabled(),
      _settingsService.getThemeMode(),
      loadGoals(),
      _secureStorageService.readWithMigration(
        secureKey: 'display_name_$_currentUserId',
        legacyPrefsKey: 'display_name_$_currentUserId',
      ),
    ]);

    final themeId = results[0] as String;
    final languageCode = results[1] as String;
    final vibration = results[2] as bool;
    final sound = results[3] as bool;
    final confetti = results[4] as bool;
    final ttsEnabled = results[5] as bool;
    final customZikrs = results[6] as List<ZikrModel>;
    final editedDefaultZikrs = results[7] as List<ZikrModel>;
    final selectedZikrId = results[8] as String?;
    final savedCount = results[9] as int;
    final reminderEnabled = results[10] as bool;
    final themeMode = results[11] as String;
    final goals = results[12] as List<Goal>;
    _profileDisplayName = results[13] as String?;

    final platformBrightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final isSystemDark = platformBrightness == Brightness.dark;
    final isDarkMode = themeMode == 'dark' || (themeMode == 'system' && isSystemDark);

    final prefs = await SharedPreferences.getInstance();
    final animationSpeed = prefs.getInt('animation_speed') ?? 0;
    final currentLanguage = languageCode;

    debugPrint('🏠 HomePage _loadSettings:');
    debugPrint('🏠 languageCode from settings: $languageCode');
    debugPrint('🏠 currentLanguage from SharedPreferences: $currentLanguage');
    debugPrint('🏠 Using language: $currentLanguage');

    // Dynamic localization helper'ı güncelle
    await DynamicLocalizationHelper.setLanguage(currentLanguage);

    for (final edited in editedDefaultZikrs) {
      final idx = _defaultZikrs.indexWhere((z) => z.id == edited.id);
      if (idx != -1) {
        _defaultZikrs[idx] = edited.copyWith(isEditable: true);
      }
    }

    ZikrModel selectedZikr = _defaultZikrs[0];
    if (selectedZikrId != null) {
      for (final zikr in [..._defaultZikrs, ...customZikrs]) {
        if (zikr.id == selectedZikrId) {
          selectedZikr = zikr;
          break;
        }
      }
    }
    final persistedTarget = await _resolveTargetForZikr(selectedZikr);

    setState(() {
      // Sistem / sadece koyu moda göre tema seçimi
      _currentTheme = AppThemes.getThemeForMode(themeId, isDarkMode);
      debugPrint('🎨 Theme loaded: $themeId (dark: $isDarkMode, themeMode: $themeMode)');
      _currentLanguage = currentLanguage; // SharedPreferences'ten gelen dil
      _localizations = AppLocalizations(currentLanguage);
      debugPrint('🌐 Language loaded: $currentLanguage');
      _isVibrationOn = vibration;
      _isSoundOn = sound;
      _isConfettiOn = confetti;
      _isTtsOn = ttsEnabled;
      _isReminderEnabled = reminderEnabled;
      _customZikrs = customZikrs;
      _counter = savedCount;
      _goals = goals;
      
      // Animasyon hızına göre controller ayarları
      _updateAnimationSpeed(animationSpeed);
      _selectedZikr = selectedZikr;
      _target = persistedTarget;
      _settingsReady = true;
    });
    
    debugPrint('✅ Settings loaded successfully');

    final totalZikrs = prefs.getInt('total_zikrs_$_currentUserId') ?? 0;
    _refreshCupsCache(prefs, totalZikrs);

    // Batch sync'i başlat
    _startBatchSync();
    } catch (e) {
      debugPrint('Settings load failed: $e');
      if (mounted) {
        setState(() => _settingsReady = true);
      }
    }
  }

  Future<void> _initializeTts() async {
    final languageCode = await _settingsService.getLanguage();
    await _ttsService.initialize(languageCode);
    final rate = await _settingsService.getTtsRate();
    final pitch = await _settingsService.getTtsPitch();
    final voice = await _settingsService.getTtsVoice();
    await _ttsService.setRate(rate);
    await _ttsService.setPitch(pitch);
    if (voice != null && voice.isNotEmpty) {
      await _ttsService.setVoiceByName(voice);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _buttonAnimationController.dispose();
    _counterAnimationController.dispose();
    _neonAnimationController.dispose();
    _catCelebrateController.dispose();
    _catSleepTimer?.cancel();
    _ttsService.dispose();
    
    // Batch sync'i durdur
    _stopBatchSync();
    
    // Dialog durumlarını temizle
    DialogManager.resetAllStates();
    
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    debugPrint('🏠 HomePage didChangeDependencies called');
    // Her sayfa değişiminde dil kontrolü yap
    _refreshLanguage();
  }

  Future<void> _refreshLanguage() async {
    final currentLanguage = await _settingsService.getLanguage();
    
    debugPrint('🏠 _refreshLanguage called');
    debugPrint('🏠 Current _currentLanguage: $_currentLanguage');
    debugPrint('🏠 Language from SharedPreferences: $currentLanguage');
    
    // Dynamic localization helper'ı güncelle
    await DynamicLocalizationHelper.setLanguage(currentLanguage);
    
    if (_currentLanguage != currentLanguage) {
      debugPrint('🏠 Language changed in didChangeDependencies: $_currentLanguage -> $currentLanguage');
      setState(() {
        _currentLanguage = currentLanguage;
        _localizations = AppLocalizations(currentLanguage);
      });
      
      // Ana uygulamaya dil değişimini bildir
      if (widget.onLanguageChanged != null) {
        widget.onLanguageChanged!(currentLanguage);
      }
      
      // Tüm sayfaları zorla yenile
      debugPrint('🏠 Forcing UI refresh with new language');
    } else {
      debugPrint('🏠 Language unchanged, no refresh needed');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      // Apply widget taps before painting so the home counter matches storage.
      try {
        await WidgetService.syncWidgetCounter();
      } catch (e) {
        debugPrint('Widget counter sync skipped on resume: $e');
      }
      final savedCount = await _settingsService.getCurrentCount();
      final goals = await _settingsService.getGoals();
      if (!mounted) return;
      setState(() {
        _counter = savedCount;
        _goals = goals;
      });
      await _checkAndUnlockAchievements();

      // Animasyon hızını güncelle (ayarlardan değiştirilmiş olabilir)
      final prefs = await SharedPreferences.getInstance();
      final animationSpeed = prefs.getInt('animation_speed') ?? 2;
      _updateAnimationSpeed(animationSpeed);
    } else if (state == AppLifecycleState.paused) {
      // Apply widget taps first so a later widget refresh cannot overwrite them.
      try {
        await WidgetService.syncWidgetCounter();
      } catch (e) {
        debugPrint('Widget counter sync skipped on pause: $e');
      }
    }
  }

  void _updateAnimationSpeed(int speed) {
    // Animasyon hızını güncelle
    switch (speed) {
      case 0: // Kapalı
        _buttonAnimationController.duration = const Duration(milliseconds: 0);
        _counterAnimationController.duration = const Duration(milliseconds: 0);
        _catCelebrateController.duration = const Duration(milliseconds: 0);
        _neonAnimationController.duration = const Duration(milliseconds: 0);
        _neonAnimationController.stop();
        break;
      case 1: // Yavaş
        _buttonAnimationController.duration = const Duration(milliseconds: 200);
        _counterAnimationController.duration = const Duration(milliseconds: 150);
        _catCelebrateController.duration = const Duration(milliseconds: 900);
        _neonAnimationController.duration = const Duration(milliseconds: 2500);
        _neonAnimationController.repeat(reverse: true);
        break;
      case 2: // Normal
        _buttonAnimationController.duration = const Duration(milliseconds: 100);
        _counterAnimationController.duration = const Duration(milliseconds: 80);
        _catCelebrateController.duration = const Duration(milliseconds: 700);
        _neonAnimationController.duration = const Duration(milliseconds: 1500);
        _neonAnimationController.repeat(reverse: true);
        break;
      case 3: // Hızlı
        _buttonAnimationController.duration = const Duration(milliseconds: 50);
        _counterAnimationController.duration = const Duration(milliseconds: 30);
        _catCelebrateController.duration = const Duration(milliseconds: 420);
        _neonAnimationController.duration = const Duration(milliseconds: 800);
        _neonAnimationController.repeat(reverse: true);
        break;
    }
  }

  void _incrementCounter() async {
    if (!_settingsReady) return;
    setState(() => _counter++);

    // Dokunuşa anında tepki: animasyon/ses/titreşim, disk I/O'nun bitmesini beklemeden hemen tetiklenir.
    _buttonAnimationController.forward().then((_) {
      _buttonAnimationController.reverse();
    });
    _counterAnimationController.forward().then((_) => _counterAnimationController.reverse());
    if (_isSoundOn) _audioManager.playClick();
    if (_isVibrationOn) _feedbackManager.vibrateLight();

    await _counterLogic.incrementCounter(
      _counter,
      _selectedZikr?.id,
      userId: _currentUserId,
    );

    final prefsAfterTap = await SharedPreferences.getInstance();
    final totalZikrs = prefsAfterTap.getInt('total_zikrs_$_currentUserId') ?? 0;
    debugPrint('Zikir count saved locally: $totalZikrs');

    // Not: Her tıklamada cloud upload yapılmaz.
    // Cloud sync; leaderboard ekranı açılışında ve rate-limit'li refresh ile yapılır.

    if (_isTtsOn) {
      await _ttsService.speakZikr(_selectedZikr);
    }
    final result = await _counterLogic.updateGoalProgress(_goals, _selectedZikr?.id);
    
    final updatedGoals = result['goals'] as List<Goal>;
    final streakInfo = result['streakInfo'] as Map<String, dynamic>?;
    final goalType = result['goalType'] as String?;
    
    bool goalCompleted = false;
    int completedCount = 0;
    
    for (var goal in updatedGoals) {
      final oldGoal = _goals.firstWhere((g) => g.id == goal.id, orElse: () => goal);
      if (!oldGoal.isCompleted && goal.isCompleted) {
        goalCompleted = true;
        completedCount++;
        
        // Her trophy için ayrı bildirim (gecikme ile)
        final delay = Duration(milliseconds: 500 + (completedCount - 1) * 4500);
        Future.delayed(delay, () {
          if (mounted) {
            _showGoalCompletedNotification(goal, streakInfo, goal.type);
          }
        });
      }
    }
    
    setState(() {
      _goals = updatedGoals;
      if (streakInfo != null) {
        _lastStreakInfo = streakInfo;
      }
    });

    // Kupa kontrolü
    await _checkAndUnlockAchievements();

    if (CountCycle.completedRound(count: _counter, sessionTarget: _target)) {
      _wakeCatForTarget();
      _showSuccessAnimation();
    }
  }

  void _showGoalCompletedNotification(Goal goal, Map<String, dynamic>? streakInfo, String? goalType) {
    if (!mounted) return;
    
    // Önceki snackbar'ı kapat
    ScaffoldMessenger.of(context).clearSnackBars();
    
    if (!DialogManager.canShowSnackbar()) return;
    
    DialogManager.onSnackbarShown();
    
    final typeLabel = goalType == 'daily' ? _localizations.dailyGoal :
                     goalType == 'weekly' ? _localizations.weeklyGoal :
                     _localizations.monthlyGoal;
    
    // Kısa gecikme ile göster (önceki snackbar'ın kapanması için)
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _localizations.goalCompleted,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: _homeSnackForeground,
                            ),
                          ),
                          Text(
                            '$typeLabel: ${goal.targetCount}',
                            style: TextStyle(
                              fontSize: 14,
                              color: _homeSnackForeground.withValues(alpha: 0.86),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (streakInfo != null && streakInfo['streak'] > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text(
                          '${streakInfo['streak']} ${_localizations.translate('streak_continues') ?? 'streak'}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: _homeSnackForeground,
                          ),
                        ),
                        if (streakInfo['isNewBest'] == true) ...[
                          const SizedBox(width: 8),
                          const Text('⭐', style: TextStyle(fontSize: 18)),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          backgroundColor: _homeSnackBackground,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ).closed.then((_) => DialogManager.onSnackbarHidden());
    });
  }

  Color get _homeSnackBackground => _currentTheme.primaryColor;

  Color get _homeSnackForeground =>
      _homeSnackBackground.computeLuminance() > 0.45
          ? _currentTheme.textColor
          : Colors.white;

  void _wakeCatForTarget() {
    if (!_isCatTheme || !mounted) return;
    _catSleepTimer?.cancel();
    setState(() => _catAwake = true);
    if (_catCelebrateController.duration != Duration.zero) {
      _catCelebrateController.forward(from: 0);
    }
    _catSleepTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() => _catAwake = false);
    });
  }

  void _showSuccessAnimation() {
    if (_isVibrationOn) _feedbackManager.vibrateSuccess();
    if (_isSoundOn) _audioManager.playSuccess();

    if (_isConfettiOn) {
      setState(() => _showConfetti = true);

      if (!DialogManager.canShowDialog()) return;
      
      DialogManager.onDialogOpened();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => SuccessDialog(
          count: _counter,
          onContinue: () {
            if (mounted) {
              setState(() => _showConfetti = false);
            }
          },
          onReset: () {
            if (mounted) {
              _resetCounter();
            }
          },
          themeConfig: _currentTheme,
          localizations: _localizations,
        ),
      ).then((_) => DialogManager.onDialogClosed());
    }
  }

  Future<void> _syncToLeaderboard() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final totalZikrs = prefs.getInt('total_zikrs_$_currentUserId') ?? 0;
      final username = await _secureStorageService.readWithMigration(
            secureKey: 'username_$_currentUserId',
            legacyPrefsKey: 'username_$_currentUserId',
          ) ??
          'user';
      final storedDisplayName = await _secureStorageService.readWithMigration(
        secureKey: 'display_name_$_currentUserId',
        legacyPrefsKey: 'display_name_$_currentUserId',
      );
      final displayName = (storedDisplayName != null)
          ? (() {
              final t = storedDisplayName.trim();
              if (t.isNotEmpty && !_isOldDefaultDisplayName(t)) return t;
              return _getZikrDefaultDisplayName();
            })()
          : _getZikrDefaultDisplayName();
      final avatarUrl = await _secureStorageService.readWithMigration(
        secureKey: 'avatar_url_$_currentUserId',
        legacyPrefsKey: 'avatar_url_$_currentUserId',
      );

      // Supabase'e profil oluştur/güncelle
      final now = DateTime.now();
      final updatedUserProfile = UserProfile(
        userId: _currentUserId,
        username: displayName,
        displayName: displayName,
        avatarUrl: avatarUrl,
        totalZikrs: totalZikrs,
        lastZikrDate: now,
        createdAt: now,
        updatedAt: now,
      );

      // Leaderboard'a ekle (kullanıcı sıralamada görünsün istiyorsa)
      final showInLeaderboard = await _settingsService.getShowInLeaderboard();
      if (showInLeaderboard) {
        await _supabaseService.updateDailyLeaderboard(_currentUserId, totalZikrs);
        await _supabaseService.updateWeeklyLeaderboard(_currentUserId, totalZikrs);
        await _supabaseService.updateMonthlyLeaderboard(_currentUserId, totalZikrs);
      }
      debugPrint('✅ Auto-sync to leaderboard: $username ($totalZikrs zikrs)');
    } catch (e) {
      debugPrint('❌ Error auto-syncing to leaderboard: $e');
    }
  }

  void _resetCounter() async {
    if (!_settingsReady) return;
    setState(() {
      _counter = 0;
      _showConfetti = false;
    });
    await _counterLogic.resetCounter();
    if (_isVibrationOn) _feedbackManager.vibrateMedium();
  }

  // Kupa kontrolü
  Future<void> _checkAndUnlockAchievements() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now();
      final todayKey = '${today.year}_${today.month}_${today.day}';
      final lastCheckDate = prefs.getString('last_achievement_check_$_currentUserId') ?? '';
      
      // Günlük kontrolü sıfırla - sadece günlük kupaları sıfırla
      if (lastCheckDate != todayKey) {
        // Sadece günlük kupaları sıfırla
        await prefs.remove('daily_warrior_unlocked_$_currentUserId');
        await prefs.setString('last_achievement_check_$_currentUserId', todayKey);
        debugPrint('📅 Daily achievements reset for $todayKey');
      }
      
      final totalZikrs = prefs.getInt('total_zikrs_$_currentUserId') ?? 0;
      
      debugPrint('Checking achievements for $totalZikrs zikrs');
      
      // Leaderboard senkronizasyonu (varsayılan: kapalı)
      final leaderboardEnabled = await _settingsService.getShowInLeaderboard();
      if (leaderboardEnabled) {
        // Batch sync kullan - her 5 dakikada bir veya 10 zikir biriktiğinde
        // Aktif sayaç değiştiğinde batch sync tetikle
        final previousZikrs = prefs.getInt('previous_zikrs_$_currentUserId') ?? 0;
        if (totalZikrs > previousZikrs) {
          // Batch sync'i tetikle - 10 zikir biriktiğinde sync edecek
          _batchSyncToLeaderboard();
        }
        await prefs.setInt('previous_zikrs_$_currentUserId', totalZikrs);
      }
      
      // Bronz Kupa - 100 zikir (kalıcı)
      if (totalZikrs >= 100) {
        final bronzeUnlocked = prefs.getBool('bronze_kupa_unlocked_$_currentUserId') ?? false;
        if (!bronzeUnlocked) {
          debugPrint('🥉 Bronze Kupa unlocked!');
          _showAchievementNotification(
            '🥉 ${_localizations.bronzeCup}',
            _localizations.getCupUnlockedMessage(_localizations.bronzeCup),
          );
          await prefs.setBool('bronze_kupa_unlocked_$_currentUserId', true);
          await _publishTrophyIfSharing('bronze_kupa');
        }
      }
      
      // Gümüş Kupa - 500 zikir (kalıcı)
      if (totalZikrs >= 500) {
        final silverUnlocked = prefs.getBool('silver_kupa_unlocked_$_currentUserId') ?? false;
        if (!silverUnlocked) {
          debugPrint('🥈 Silver Kupa unlocked!');
          _showAchievementNotification(
            '🥈 ${_localizations.silverCup}',
            _localizations.getCupUnlockedMessage(_localizations.silverCup),
          );
          await prefs.setBool('silver_kupa_unlocked_$_currentUserId', true);
          await _publishTrophyIfSharing('silver_kupa');
        }
      }
      
      // Altın Kupa - 1000 zikir (kalıcı)
      if (totalZikrs >= 1000) {
        final goldUnlocked = prefs.getBool('gold_kupa_unlocked_$_currentUserId') ?? false;
        if (!goldUnlocked) {
          debugPrint('🥇 Gold Kupa unlocked!');
          _showAchievementNotification(
            '🥇 ${_localizations.goldCup}',
            _localizations.getCupUnlockedMessage(_localizations.goldCup),
          );
          await prefs.setBool('gold_kupa_unlocked_$_currentUserId', true);
          await _publishTrophyIfSharing('gold_kupa');
        }
      }
      
      // Elmas Kupa - 5000 zikir (kalıcı)
      if (totalZikrs >= 5000) {
        final diamondUnlocked = prefs.getBool('diamond_kupa_unlocked_$_currentUserId') ?? false;
        if (!diamondUnlocked) {
          debugPrint('💎 Diamond Kupa unlocked!');
          _showAchievementNotification(
            '💎 ${_localizations.diamondCup}',
            _localizations.getCupUnlockedMessage(_localizations.diamondCup),
          );
          await prefs.setBool('diamond_kupa_unlocked_$_currentUserId', true);
          await _publishTrophyIfSharing('diamond_kupa');
        }
      }
      
      // Platin Kupa - 10000 zikir (kalıcı)
      if (totalZikrs >= 10000) {
        final platinumUnlocked = prefs.getBool('platinum_kupa_unlocked_$_currentUserId') ?? false;
        if (!platinumUnlocked) {
          debugPrint('🏆 Platinum Kupa unlocked!');
          _showAchievementNotification(
            '🏆 ${_localizations.platinumCup}',
            _localizations.getCupUnlockedMessage(_localizations.platinumCup),
          );
          await prefs.setBool('platinum_kupa_unlocked_$_currentUserId', true);
          await _publishTrophyIfSharing('platinum_kupa');
        }
      }
      
      // Günlük Savaşçı - 1000 zikir/gün (günlük)
      final todayZikrs = DailyCountKeys.readCount(
        canonicalCount: prefs.getInt(DailyCountKeys.canonicalKey(today)),
        legacyCount: prefs.getInt(DailyCountKeys.legacyKey(today, _currentUserId)),
      );
      if (todayZikrs >= 1000) {
        final dailyWarriorUnlocked = prefs.getBool('daily_warrior_unlocked_$_currentUserId') ?? false;
        if (!dailyWarriorUnlocked) {
          debugPrint('⚔️ Daily Warrior unlocked!');
          _showAchievementNotification(
            '⚔️ ${_localizations.dailyWarrior}',
            _localizations.dailyWarriorDescription,
          );
          await prefs.setBool('daily_warrior_unlocked_$_currentUserId', true);
          await _publishTrophyIfSharing('daily_warrior');
        }
      }

      _refreshCupsCache(prefs, totalZikrs);
    } catch (e) {
      debugPrint('Error checking achievements: $e');
    }
  }

  // Kupa/rozet önbelleğini güncelle (header'daki FutureBuilder'ların her dokunuşta
  // SharedPreferences'a gitmesini önlemek için).
  void _refreshCupsCache(SharedPreferences prefs, int totalZikrs) {
    final unlockedCups = {
      'bronze_kupa': prefs.getBool('bronze_kupa_unlocked_$_currentUserId') ?? false,
      'silver_kupa': prefs.getBool('silver_kupa_unlocked_$_currentUserId') ?? false,
      'gold_kupa': prefs.getBool('gold_kupa_unlocked_$_currentUserId') ?? false,
      'diamond_kupa': prefs.getBool('diamond_kupa_unlocked_$_currentUserId') ?? false,
      'platinum_kupa': prefs.getBool('platinum_kupa_unlocked_$_currentUserId') ?? false,
    };
    final highestCup = totalZikrs >= 10000
        ? DynamicLocalizationHelper.platinum
        : totalZikrs >= 5000
            ? DynamicLocalizationHelper.diamond
            : totalZikrs >= 1000
                ? DynamicLocalizationHelper.gold
                : totalZikrs >= 500
                    ? DynamicLocalizationHelper.silver
                    : totalZikrs >= 100
                        ? DynamicLocalizationHelper.bronze
                        : DynamicLocalizationHelper.new_;
    if (!mounted) return;
    setState(() {
      _unlockedCups = unlockedCups;
      _highestCup = highestCup;
    });
  }

  Future<void> _publishTrophyIfSharing(String achievementId) async {
    final sharing = await _settingsService.getShowInLeaderboard();
    if (!sharing) return;
    try {
      await _supabaseService.unlockAchievement(_currentUserId, achievementId);
    } catch (e) {
      debugPrint('Error saving $achievementId achievement to Supabase: $e');
    }
  }

  bool get _isCatTheme => _currentTheme.id == 'cat';

  int get _displayedTarget => CountCycle.displayedTarget(
        count: _counter,
        sessionTarget: _target,
      );

  String _ofTargetLabel() {
    final shown = _displayedTarget;
    return DynamicLocalizationHelper.getText({
      'tr': 'hedef $shown',
      'en': 'of $shown',
      'ar': 'من $shown',
      'id': 'dari $shown',
      'ur': '$shown میں سے',
      'bn': '$shown এর মধ্যে',
      'ms': 'daripada $shown',
      'fa': 'از $shown',
      'fr': 'sur $shown',
      'zh': '/ $shown',
      'ja': '/ $shown',
      'ru': 'из $shown',
      'de': 'von $shown',
      'sw': 'kati ya $shown',
      'ha': 'cikin $shown',
    });
  }

  void _showAchievementNotification(String title, String message) {
    if (mounted && DialogManager.canShowSnackbar()) {
      DialogManager.onSnackbarShown();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: _homeSnackForeground,
                ),
              ),
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  color: _homeSnackForeground.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
          backgroundColor: _homeSnackBackground,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ).closed.then((_) => DialogManager.onSnackbarHidden());
    }
  }

  Widget _buildHeaderTrophyIcon(String assetPath, String fallbackEmoji) {
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Image.asset(
        assetPath,
        width: 16,
        height: 16,
        cacheWidth: 32,
        cacheHeight: 32,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Text(fallbackEmoji, style: const TextStyle(fontSize: 14));
        },
      ),
    );
  }

  Future<int> _resolveTargetForZikr(ZikrModel zikr) async {
    final savedTarget = await _settingsService.getZikrTarget(zikr.id);
    if (savedTarget != null && savedTarget > 0) {
      return ZikrCountLimit.clamp(savedTarget, fallback: zikr.defaultCount);
    }
    if (zikr.defaultCount > 0) {
      return ZikrCountLimit.clamp(zikr.defaultCount);
    }
    return 33;
  }

  Future<void> _openGoals() async {
    final goals = await _settingsService.getGoals();
    if (!mounted) return;
    setState(() => _goals = goals);
    final allZikrs = [..._defaultZikrs, ..._customZikrs];
    await showDialog<void>(
      context: context,
      builder: (context) => GoalDialog(
        themeConfig: _currentTheme,
        localizations: _localizations,
        currentGoals: goals,
        availableZikrs: allZikrs,
        currentLanguage: _currentLanguage,
        onGoalSet: (goal) async {
          final updatedGoals = upsertActiveGoal(goals, goal);
          await _settingsService.saveGoals(updatedGoals);
          if (mounted) {
            setState(() => _goals = updatedGoals);
          }
        },
      ),
    );
  }

  void _changeTarget() {
    showDialog(
      context: context,
      builder: (context) => TargetDialog(
        currentTarget: _target,
        onTargetChanged: (newTarget) {
          final selectedZikrId = _selectedZikr?.id;
          setState(() {
            _target = newTarget;
          });
          if (selectedZikrId != null) {
            unawaited(_settingsService.saveZikrTarget(selectedZikrId, newTarget));
          }
        },
        themeConfig: _currentTheme,
        localizations: _localizations,
      ),
    );
  }

  void _selectZikr() {
    final allZikrs = [..._defaultZikrs, ..._customZikrs];
    Future.wait(allZikrs.map(_resolveTargetForZikr)).then((targets) {
      if (!mounted) return;
      final targetMap = <String, int>{};
      for (int i = 0; i < allZikrs.length; i++) {
        targetMap[allZikrs[i].id] = targets[i];
      }
      showDialog(
      context: context,
      builder: (context) => ZikrSelectionDialog(
        defaultZikrs: _defaultZikrs,
        customZikrs: _customZikrs,
        selectedZikr: _selectedZikr,
        currentLanguage: _currentLanguage,
        zikrTargets: targetMap,
        onZikrSelected: (zikr) async {
          final resolvedTarget = await _resolveTargetForZikr(zikr);
          if (!mounted) return;
          final zikrChanged = zikr.id != _selectedZikr?.id;
          setState(() {
            _selectedZikr = zikr;
            _target = resolvedTarget;
            // A new dhikr starts a new session. Re-selecting the same one
            // must keep the count already stored on the device.
            if (zikrChanged) {
              _counter = 0;
            }
          });
          if (zikrChanged) {
            await _counterLogic.resetCounter();
          }
          await _settingsService.saveSelectedZikr(zikr.id);
          if (mounted) Navigator.pop(context);
        },
        onEditZikr: _openEditZikrDialog,
        onAddCustomZikr: _addCustomZikr,
        onDeleteZikr: _deleteCustomZikr,
        themeConfig: _currentTheme,
        localizations: _localizations,
      ),
      );
    });
  }

  void _openEditZikrDialog(ZikrModel zikr) async {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => EditZikrDialog(
        zikr: zikr,
        currentLanguage: _currentLanguage,
        themeConfig: _currentTheme,
        localizations: _localizations,
        onZikrUpdated: (updated) {
          final customIndex = _customZikrs.indexWhere((z) => z.id == updated.id);
          if (customIndex != -1) {
            _customZikrs[customIndex] = updated;
            _settingsService.saveCustomZikrs(_customZikrs);
          } else {
            final defaultIndex = _defaultZikrs.indexWhere((z) => z.id == updated.id);
            if (defaultIndex != -1) {
              _defaultZikrs[defaultIndex] = updated.copyWith(isEditable: true);
              unawaited(_settingsService.saveEditedDefaultZikrs(_defaultZikrs));
            }
          }
          final usableTarget = ZikrCountLimit.clamp(updated.defaultCount);
          unawaited(_settingsService.saveZikrTarget(updated.id, usableTarget));
          setState(() {
            if (_selectedZikr?.id == updated.id) {
              _selectedZikr = updated;
              _target = usableTarget;
            }
          });
        },
      ),
    );
  }

  void _addCustomZikr() {
    showDialog(
      context: context,
      builder: (context) => AddZikrDialog(
        themeConfig: _currentTheme,
        localizations: _localizations,
        currentLanguage: _currentLanguage,
        onZikrAdded: (zikr) async {
          final usable = zikr.copyWith(
            defaultCount: ZikrCountLimit.clamp(zikr.defaultCount),
          );
          setState(() {
            _customZikrs.add(usable);
            _selectedZikr = usable;
            _target = usable.defaultCount;
            _counter = 0;
          });
          await _settingsService.saveCustomZikrs(_customZikrs);
          await _settingsService.saveZikrTarget(usable.id, usable.defaultCount);
          await _settingsService.saveSelectedZikr(usable.id);
          await _counterLogic.resetCounter();
        },
      ),
    );
  }

  void _deleteCustomZikr(ZikrModel zikr) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _currentTheme.backgroundColor,
        title: Text(
          _localizations.delete,
          style: TextStyle(color: _currentTheme.textColor),
        ),
        content: Text(
          _localizations.translate('delete_zikr_confirm').replaceAll('{name}', _getZikrName(zikr)),
          style: TextStyle(color: _currentTheme.textColor.withValues(alpha: 0.7)),
          textDirection: textDirectionForLanguage(_currentLanguage),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              _localizations.cancel,
              style: TextStyle(color: _currentTheme.textColor.withValues(alpha: 0.7)),
            ),
          ),
          TextButton(
            onPressed: () async {
              final nextSelected = _defaultZikrs[0];
              final nextTarget = await _resolveTargetForZikr(nextSelected);
              if (!mounted) return;
              setState(() {
                _customZikrs.removeWhere((z) => z.id == zikr.id);
                if (_selectedZikr?.id == zikr.id) {
                  _selectedZikr = nextSelected;
                  _target = nextTarget;
                }
              });
              _settingsService.saveCustomZikrs(_customZikrs);
              Navigator.pop(context);
            },
            child: Text(
              _localizations.delete,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  String _getProfileDisplayName() {
    // Kullanıcı profil ekranında "Görünen ad"ı ayarladıysa onu göster,
    // aksi halde yerelleştirilmiş varsayılan başlığı kullan.
    final raw = _profileDisplayName;
    if (raw != null) {
      final t = raw.trim();
      if (t.isNotEmpty && !_isOldDefaultDisplayName(t)) {
        return t;
      }
    }
    return _getZikrDefaultDisplayName();
  }

  bool _isOldDefaultDisplayName(String value) {
    // Eski sürümlerde varsayılan olarak kaydedilmiş metinleri Zikr'e dönüştür.
    const oldDefaults = <String>{
      'Kullanıcı',
      'Zikir Çalışanı',
      'Dhikr Practitioner',
      'Pengamal Zikir',
      'الذاكر',
      'user',
      'User',
    };
    return oldDefaults.contains(value);
  }

  String _getZikrDefaultDisplayName() {
    return DynamicLocalizationHelper.getText({
      'tr': 'Zikir',
      'en': 'Dhikr',
      'ar': 'الذكر',
      'id': 'Dzikir',
      'ur': 'ذکر',
      'bn': 'যিকির',
      'ms': 'Zikir',
      'fa': 'ذکر',
      'fr': 'Dhikr',
      'zh': '赞念',
      'ja': 'ズィクル',
      'ru': 'Зикр',
      'de': 'Dhikr',
      'sw': 'Dhikri',
      'ha': 'Zikir',
    });
  }

  // Başka bir ekrana geçerken neon nabız animasyonunu durdurur; ekran görünür
  // değilken gereksiz repaint yapılmasını önler, geri dönünce kaldığı yerden devam eder.
  Future<dynamic> _pushWithNeonPause(BuildContext ctx, Route route) {
    final wasAnimating = _neonAnimationController.isAnimating;
    if (wasAnimating) _neonAnimationController.stop();
    return Navigator.push(ctx, route).then((result) {
      if (wasAnimating && mounted) _neonAnimationController.repeat(reverse: true);
      return result;
    });
  }

  void _openSettings() {
    _pushWithNeonPause(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          themeConfig: _currentTheme,
          localizations: _localizations,
          currentUserId: _currentUserId,
          onSettingsChanged: () {
            _loadSettings();
            setState(() {});
          },
          onLanguageChanged: widget.onLanguageChanged,
          onThemeModeChanged: (mode) {
            widget.onThemeModeChanged?.call(
              mode == 'dark' ? ThemeMode.dark : mode == 'light' ? ThemeMode.light : ThemeMode.system,
            );
          },
        ),
      ),
    ).then((_) {
      if (mounted) {
        _loadSettings();
        setState(() {});
      }
    });
  }

  void _toggleVibration() {
    setState(() => _isVibrationOn = !_isVibrationOn);
    _settingsService.saveVibration(_isVibrationOn);
    if (_isVibrationOn) _feedbackManager.vibrateMedium();
  }

  void _toggleSound() {
    setState(() => _isSoundOn = !_isSoundOn);
    _settingsService.saveSound(_isSoundOn);
    if (_isSoundOn) _audioManager.playClick();
  }

  void _toggleConfetti() {
    setState(() => _isConfettiOn = !_isConfettiOn);
    _settingsService.saveConfetti(_isConfettiOn);
  }

  void _toggleTts() async {
    final next = !_isTtsOn;
    setState(() => _isTtsOn = next);
    await _ttsService.setEnabled(next);
    final languageCode = await _settingsService.getLanguage();
    await _ttsService.setLanguage(languageCode);
  }

  String _getZikrName(ZikrModel zikr) {
    return zikr.getNameForLanguage(_currentLanguage);
  }

  @override
  Widget build(BuildContext context) {
    final progress = CountCycle.progress(
      count: _counter,
      sessionTarget: _target,
    );
    String zikrText = _selectedZikr?.getNameForLanguage('ar') ?? 'سُبْحَانَ اللّٰهِ';

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: _currentTheme.backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: _buildBackgroundDecoration(context),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildHeader(),
                  const SizedBox(height: 18),
                  _buildCounterDisplay(),
                  const SizedBox(height: 8),
                  Text(
                    _ofTargetLabel(),
                    style: TextStyle(
                      fontSize: 16,
                      color: _currentTheme.textColor.withValues(alpha: 0.62),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildTargetInfo(),
                  const SizedBox(height: 8),
                  _buildGoalsEntry(),
                  const Spacer(),
                  _buildZikrButton(zikrText, progress),
                  const Spacer(),
                  _buildBottomControls(),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            if (_showConfetti)
              ConfettiAnimation(
                onComplete: () {
                  setState(() => _showConfetti = false);
                },
              ),
          ],
        ),
      ),
    );
  }

  // Diğer widget metodları aynı kalıyor...
  // (_buildHeader, _buildCounterDisplay, vb.)
  
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Sol taraf - Avatar, profil ismi ve kupalar
          Expanded(
            child: GestureDetector(
              onTap: () async {
                await _pushWithNeonPause(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(
                      themeConfig: _currentTheme,
                      localizations: _localizations,
                      currentUserId: _currentUserId,
                    ),
                  ),
                );

                // Profil ekranından geri dönünce "Görünen ad"ı yeniden oku.
                if (!mounted) return;
                final refreshedDisplayName = await _secureStorageService.readWithMigration(
                  secureKey: 'display_name_$_currentUserId',
                  legacyPrefsKey: 'display_name_$_currentUserId',
                );
                if (!mounted) return;
                setState(() {
                  _profileDisplayName = refreshedDisplayName;
                });
              },
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _currentTheme.textColor.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      AppIcons.profile,
                      color: _currentTheme.textColor.withValues(alpha: 0.85),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Profil ismi ve kupalar
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getProfileDisplayName(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _currentTheme.textColor,
                            letterSpacing: 0.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Kazanılmış kupaları göster (önbellekten; her dokunuşta yeniden okunmaz)
                            if (_unlockedCups['bronze_kupa'] == true)
                              _buildHeaderTrophyIcon(
                                TrophyAssets.pathForCupId('bronze_kupa', catTheme: _isCatTheme),
                                '🥉',
                              ),
                            if (_unlockedCups['silver_kupa'] == true)
                              _buildHeaderTrophyIcon(
                                TrophyAssets.pathForCupId('silver_kupa', catTheme: _isCatTheme),
                                '🥈',
                              ),
                            if (_unlockedCups['gold_kupa'] == true)
                              _buildHeaderTrophyIcon(
                                TrophyAssets.pathForCupId('gold_kupa', catTheme: _isCatTheme),
                                '🥇',
                              ),
                            if (_unlockedCups['diamond_kupa'] == true)
                              _buildHeaderTrophyIcon(
                                TrophyAssets.pathForCupId('diamond_kupa', catTheme: _isCatTheme),
                                '💎',
                              ),
                            if (_unlockedCups['platinum_kupa'] == true)
                              _buildHeaderTrophyIcon(
                                TrophyAssets.pathForCupId('platinum_kupa', catTheme: _isCatTheme),
                                '🏆',
                              ),
                            const SizedBox(width: 4),
                            Text(
                              _highestCup ?? DynamicLocalizationHelper.new_,
                              style: TextStyle(
                                fontSize: 12,
                                color: _currentTheme.textColor.withValues(alpha: 0.7),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Sağ taraf - İstatistikler, leaderboard ve ayarlar
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () {
                  _pushWithNeonPause(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SettingsScreen(
                        themeConfig: _currentTheme,
                        localizations: _localizations,
                        currentUserId: _currentUserId,
                        onSettingsChanged: () {
                          _loadSettings();
                          setState(() {});
                        },
                        onLanguageChanged: widget.onLanguageChanged,
                        onThemeModeChanged: (mode) {
                          widget.onThemeModeChanged?.call(
                            mode == 'dark' ? ThemeMode.dark : mode == 'light' ? ThemeMode.light : ThemeMode.system,
                          );
                        },
                      ),
                    ),
                  ).then((_) {
                    if (mounted) {
                      _loadSettings();
                      setState(() {});
                    }
                  });
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _currentTheme.textColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    AppIcons.settings,
                    color: _currentTheme.textColor.withValues(alpha: 0.9),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCounterDisplay() {
    final countText = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        '$_counter',
        style: TextStyle(
          fontSize: 88 * _fontSize,
          fontWeight: FontWeight.w600,
          color: _currentTheme.textColor,
          height: 1,
          letterSpacing: -1,
        ),
      ),
    );
    // Cat theme keeps the number still. Other themes may pulse the count.
    final count = _isCatTheme
        ? countText
        : ScaleTransition(
            scale: _counterScaleAnimation,
            child: countText,
          );

    if (!_isCatTheme) return count;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: count),
          AnimatedBuilder(
            animation: _catHopAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _catAwake ? _catHopAnimation.value : 0),
                child: child,
              );
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Image.asset(
                _catAwake ? TrophyAssets.catAwake : TrophyAssets.catSitting,
                key: ValueKey<bool>(_catAwake),
                height: 112,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsEntry() {
    final activeGoals = _goals.where((g) => !g.isCompleted && !g.isExpired()).toList();
    final label = activeGoals.isEmpty
        ? _localizations.goals
        : activeGoals
            .map((goal) {
              final typeLabel = goal.type == 'daily'
                  ? _localizations.dailyGoal
                  : goal.type == 'weekly'
                      ? _localizations.weeklyGoal
                      : _localizations.monthlyGoal;
              return '$typeLabel ${goal.currentProgress}/${goal.targetCount}';
            })
            .join('  ·  ');
    return Semantics(
      button: true,
      label: _localizations.goals,
      child: GestureDetector(
        key: const Key('goals-entry'),
        onTap: _openGoals,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width - 48,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _currentTheme.textColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _currentTheme.textColor.withValues(alpha: 0.14),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            AppIcons.goals,
                            size: 14,
                            color: _currentTheme.textColor.withValues(alpha: 0.7),
                          ),
                        ),
                        TextSpan(text: '  $label'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14 * _fontSize,
                      fontWeight: FontWeight.w600,
                      color: _currentTheme.textColor.withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTargetInfo() {
    final zikrName = _selectedZikr != null
        ? _getZikrName(_selectedZikr!)
        : DefaultZikrs.zikrs.first.getNameForLanguage(_currentLanguage);
    return GestureDetector(
      onTap: _selectZikr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            zikrName,
            style: TextStyle(
              fontSize: 16 * _fontSize,
              fontWeight: FontWeight.w600,
              color: _currentTheme.textColor,
            ),
            textDirection: textDirectionForLanguage(_currentLanguage),
          ),
          Text(
            '  ·  ${_localizations.target} $_target',
            style: TextStyle(
              fontSize: 15 * _fontSize,
              color: _currentTheme.textColor.withValues(alpha: 0.62),
            ),
          ),
          Icon(
            Icons.expand_more_rounded,
            color: _currentTheme.textColor.withValues(alpha: 0.55),
            size: 20,
          ),
        ],
      ),
    );
  }

  // Tema/dil/font boyutu değişmediği sürece aynı TextStyle'ı yeniden kullanır
  // (her dokunuşta GoogleFonts çağrısı ile yeni obje oluşturmayı önler).
  TextStyle _getZikrButtonTextStyle() {
    final key = '$_currentLanguage-${_currentTheme.textColor.toARGB32()}-$_fontSize';
    final cached = _zikrButtonTextStyle;
    if (cached != null && _zikrButtonStyleKey == key) {
      return cached;
    }
    final phraseColor = _currentTheme.textColor;
    final style = isRtlLanguage(_currentLanguage)
        ? GoogleFonts.notoNaskhArabic(
            fontSize: 26 * _fontSize,
            fontWeight: FontWeight.w600,
            color: phraseColor,
          )
        : GoogleFonts.notoSans(
            fontSize: 24 * _fontSize,
            fontWeight: FontWeight.w600,
            color: phraseColor,
          );
    _zikrButtonStyleKey = key;
    _zikrButtonTextStyle = style;
    return style;
  }

  Widget _buildZikrButton(String zikrText, double progress) {
    final ringColor = _currentTheme.goldGradient.colors.first;
    return ScaleTransition(
      scale: _buttonScaleAnimation,
      child: SizedBox(
        width: 248,
        height: 248,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(236, 236),
              painter: ProgressRingPainter(
                progress: progress,
                trackColor: _currentTheme.textColor.withValues(alpha: 0.12),
                progressColor: ringColor,
                strokeWidth: 5,
              ),
            ),
            Semantics(
              label: _localizations.incrementCounter,
              child: GestureDetector(
                onTap: _incrementCounter,
                child: Container(
                  width: 204,
                  height: 204,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentTheme.textColor.withValues(alpha: 0.04),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text(
                        zikrText,
                        style: _getZikrButtonTextStyle(),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Semantics(
                label: _localizations.resetCounter,
                child: GestureDetector(
                  onTap: _resetCounter,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentTheme.textColor.withValues(alpha: 0.10),
                    ),
                    child: Icon(
                      AppIcons.refresh,
                      color: _currentTheme.textColor.withValues(alpha: 0.7),
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildControlButton(
            icon: AppIcons.statistics,
            label: DynamicLocalizationHelper.statistics,
            isActive: true,
            onTap: () {
              _pushWithNeonPause(
                context,
                MaterialPageRoute(
                  builder: (context) => StatisticsScreenNew(
                    themeConfig: _currentTheme,
                    localizations: _localizations,
                    currentUserId: _currentUserId,
                  ),
                ),
              );
            },
            size: 48,
          ),
          const SizedBox(width: 28),
          _buildControlButton(
            icon: AppIcons.leaderboard,
            label: DynamicLocalizationHelper.leaderboard,
            isActive: true,
            onTap: () {
              _pushWithNeonPause(
                context,
                MaterialPageRoute(
                  builder: (context) => LeaderboardScreen(
                    themeConfig: _currentTheme,
                    localizations: _localizations,
                    currentUserId: _currentUserId,
                  ),
                ),
              );
            },
            size: 48,
          ),
          const SizedBox(width: 28),
          _buildControlButton(
            icon: AppIcons.trophies,
            label: DynamicLocalizationHelper.getText({
              'tr': 'Kupalar',
              'en': 'Trophies',
              'ar': 'الكؤوس',
              'id': 'Piala',
              'ur': 'ٹرافیاں',
              'bn': 'ট্রফি',
              'ms': 'Piala',
              'fa': 'جام‌ها',
              'fr': 'Trophées',
              'zh': '奖杯',
              'ja': 'トロフィー',
              'ru': 'Трофеи',
              'de': 'Trophäen',
              'sw': 'Tuzo',
              'ha': 'Kofuna',
            }),
            isActive: true,
            onTap: () {
              _pushWithNeonPause(
                context,
                MaterialPageRoute(
                  builder: (context) => KupaScreenNew(
                    themeConfig: _currentTheme,
                    localizations: _localizations,
                    currentUserId: _currentUserId,
                    currentZikrCount: 0,
                  ),
                ),
              );
            },
            size: 48,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    required double size,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: _currentTheme.textColor.withValues(alpha: 0.78),
            size: 26,
          ),
        ),
      ),
    );
  }

  // Batch sync metotları
  void _startBatchSync() {
    _batchSyncTimer?.cancel();
    debugPrint('⏸️ Batch cloud sync disabled by policy');
  }

  void _stopBatchSync() {
    _batchSyncTimer?.cancel();
    debugPrint('⏹️ Batch sync stopped');
  }

  Future<void> _batchSyncToLeaderboard() async {
    // Policy gereği HomePage tarafından cloud sync tetiklenmez.
    return;
  }
}

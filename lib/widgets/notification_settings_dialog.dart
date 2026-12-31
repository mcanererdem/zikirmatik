import 'package:flutter/material.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/theme_model.dart';
import '../utils/localizations.dart';
import '../utils/dynamic_localization_helper.dart';
import '../services/settings_service.dart';
import '../services/notification_service.dart';
import '../ui/app_icons.dart';
import '../ui/calm_style.dart';

class NotificationSettingsDialog extends StatefulWidget {
  final ThemeConfig themeConfig;
  final AppLocalizations localizations;

  const NotificationSettingsDialog({
    super.key,
    required this.themeConfig,
    required this.localizations,
  });

  @override
  State<NotificationSettingsDialog> createState() => _NotificationSettingsDialogState();
}

class _NotificationSettingsDialogState extends State<NotificationSettingsDialog> {
  bool _isNotificationEnabled = false;
  List<String> _selectedDays = [];
  TimeOfDay _morningTime = const TimeOfDay(hour: 6, minute: 0);
  TimeOfDay _eveningTime = const TimeOfDay(hour: 18, minute: 0);
  bool _morningNotification = true;
  bool _eveningNotification = true;
  
  final SettingsService _settingsService = SettingsService();
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
    tz.initializeTimeZones();
  }

  Future<void> _loadSettings() async {
    final isNotificationEnabled = await _settingsService.getReminderEnabled();
    final selectedDays = await _settingsService.getNotificationDays();
    final morningTime = await _settingsService.getMorningNotificationTime();
    final eveningTime = await _settingsService.getEveningNotificationTime();
    final morningNotification = await _settingsService.getMorningNotificationEnabled();
    final eveningNotification = await _settingsService.getEveningNotificationEnabled();

    setState(() {
      _isNotificationEnabled = isNotificationEnabled;
      _selectedDays = selectedDays;
      _morningTime = morningTime;
      _eveningTime = eveningTime;
      _morningNotification = morningNotification;
      _eveningNotification = eveningNotification;
    });
  }

  Future<void> _saveSettings() async {
    try {
      debugPrint('Saving notification settings...');
      debugPrint('Enabled: $_isNotificationEnabled');
      debugPrint('Morning enabled: $_morningNotification');
      debugPrint('Evening enabled: $_eveningNotification');
      debugPrint('Morning time: $_morningTime');
      debugPrint('Evening time: $_eveningTime');
      debugPrint('Selected days: $_selectedDays');

      await _settingsService.saveReminderEnabled(_isNotificationEnabled);
      await _settingsService.saveNotificationDays(_selectedDays);
      await _settingsService.saveMorningNotificationTime(_morningTime);
      await _settingsService.saveEveningNotificationTime(_eveningTime);
      await _settingsService.saveMorningNotificationEnabled(_morningNotification);
      await _settingsService.saveEveningNotificationEnabled(_eveningNotification);

      // Bildirimleri yeniden planla (izin varsa)
      if (_isNotificationEnabled) {
        final granted = await _requestNotificationPermissionWithRationale(context);
        if (granted) {
          await _notificationService.requestExactAlarmsPermission();
          await _notificationService.scheduleReminderNotifications(
            selectedDays: _selectedDays,
            morningTime: _morningTime,
            eveningTime: _eveningTime,
            morningEnabled: _morningNotification,
            eveningEnabled: _eveningNotification,
          );
        } else {
          await _settingsService.saveReminderEnabled(false);
          setState(() => _isNotificationEnabled = false);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  DynamicLocalizationHelper.getText({
                    'tr': 'Bildirimler için izin gerekli. Ayarlardan açabilirsiniz.',
                    'en': 'Notification permission required. You can enable it in Settings.',
                    'ar': 'الإشعارات تتطلب إذناً. يمكنك تفعيله من الإعدادات.',
                    'id': 'Izin notifikasi diperlukan. Aktifkan di Pengaturan.',
                    'ur': 'نوٹیفکیشن کے لیے اجازت ضروری ہے۔ آپ اسے ترتیبات میں فعال کر سکتے ہیں۔',
                    'ms': 'Izin pemberitahuan diperlukan. Anda boleh mengaktifkannya dalam Tetapan.',
                    'fa': 'برای اعلان‌ها اجازه لازم است. از تنظیمات فعال کنید.',
                    'zh': '需要通知权限。可在设置中开启。',
                    'ja': '通知の許可が必要です。設定で有効にできます。',
                    'ru': 'Нужно разрешение на уведомления. Включите в настройках.',
                    'de': 'Benachrichtigungsberechtigung nötig. In Einstellungen aktivieren.',
                    'bn': 'বিজ্ঞপ্তির অনুমতি প্রয়োজন। সেটিংস থেকে চালু করতে পারেন।',
                    'fr': 'Autorisation de notification requise. Vous pouvez l\'activer dans les paramètres.',
                    'sw': 'Ruhusa ya arifa inahitajika. Unaweza kuiwasha katika Mipangilio.',
                    'ha': 'Ana bukatar izinin sanarwa. Za ka iya kunna shi a Saituna.',
}),
                ),
              ),
            );
          }
        }
      } else {
        await _notificationService.cancelReminderNotifications();
      }

      debugPrint('Notification settings saved successfully');
    } catch (e) {
      debugPrint('Error saving notification settings: $e');
    }
  }

  /// Android 13+ POST_NOTIFICATIONS isteği; gerekirse rationale gösterir.
  Future<bool> _requestNotificationPermissionWithRationale(BuildContext context) async {
    var status = await Permission.notification.status;
    if (status.isGranted) return true;
    if (status.isDenied) {
      final shouldOpen = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            DynamicLocalizationHelper.getText({
              'tr': 'Bildirim izni',
              'en': 'Notification permission',
              'ar': 'إذن الإشعارات',
              'id': 'Izin notifikasi',
              'ur': 'نوٹیفکیشن کی اجازت',
              'ms': 'Kebenaran pemberitahuan',
              'zh': '通知权限',
              'ja': '通知の許可',
              'ru': 'Разрешение уведомлений',
              'de': 'Benachrichtigungsberechtigung',
              'bn': 'বিজ্ঞপ্তির অনুমতি',
              'fa': 'مجوز اعلان',
              'fr': 'Autorisation de notification',
              'sw': 'Ruhusa ya arifa',
              'ha': 'Izinin sanarwa',
}),
          ),
          content: Text(
            DynamicLocalizationHelper.getText({
              'tr': 'Zikir hatırlatıcılarının çalışması için bildirim izni gereklidir. İzin verilsin mi?',
              'en': 'Notification permission is needed for dhikr reminders. Allow?',
              'ar': 'مطلوب إذن الإشعارات لتذكيرات الذكر. السماح؟',
              'id': 'Izin notifikasi diperlukan untuk pengingat zikir. Izinkan?',
              'ur': 'ذکر کی یاد دہانیوں کے لیے نوٹیفکیشن کی اجازت ضروری ہے۔ کیا اجازت دی جائے؟',
              'ms': 'Izin pemberitahuan diperlukan untuk pengingat dhikr. Benarkan?',
              'zh': '需要通知权限以发送记念提醒。是否允许？',
              'ja': 'ジクルリマインダーには通知の許可が必要です。許可しますか？',
              'ru': 'Для напоминаний о зикре нужно разрешение. Разрешить?',
              'de': 'Für Dhikr-Erinnerungen ist die Benachrichtigungsberechtigung nötig. Erlauben?',
              'bn': 'জিকির স্মারকের জন্য বিজ্ঞপ্তির অনুমতি দরকার। অনুমতি দেবেন?',
              'fa': 'برای یادآورهای ذکر مجوز اعلان لازم است. اجازه می‌دهید؟',
              'fr': 'L\'autorisation de notification est nécessaire pour les rappels de dhikr. Autoriser ?',
              'sw': 'Ruhusa ya arifa inahitajika kwa vikumbusho vya dhikr. Ruhusu?',
              'ha': 'Ana bukatar izinin sanarwa don tunatarwar zikiri. A ba da izini?',
}),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
            ),
          ],
        ),
      );
      if (shouldOpen != true) return false;
    }
    status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> _selectTime({required bool isMorning}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isMorning ? _morningTime : _eveningTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: widget.themeConfig.accentColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isMorning) {
          _morningTime = picked;
        } else {
          _eveningTime = picked;
        }
      });
    }
  }

  void _toggleDay(String day) {
    setState(() {
      if (_selectedDays.contains(day)) {
        _selectedDays.remove(day);
      } else {
        _selectedDays.add(day);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final dialogHeight = screenHeight * 0.9; // biraz daha yüksek
    
    return Dialog(
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: dialogHeight,
          maxWidth: 500,
        ),
        decoration: CalmStyle.dialog(widget.themeConfig),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header (biraz daha kompakt)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  Icon(
                    AppIcons.reminders,
                    color: widget.themeConfig.accentColor,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      DynamicLocalizationHelper.getText({
                        'tr': 'Bildirim Ayarları',
                        'en': 'Notification Settings',
                        'ar': 'إعدادات الإشعارات',
                        'id': 'Pengaturan Notifikasi',
                        'ur': 'اطلاعات آن کریں',
                        'ms': 'Tetapan Pemberitahuan',
                        'bn': 'বিজ্ঞপ্তি সেটিংস',
                        'fa': 'تنظیمات اعلان',
                        'fr': 'Paramètres de notification',
                        'zh': '通知设置',
                        'ja': '通知設定',
                        'ru': 'Настройки уведомлений',
                        'de': 'Benachrichtigungseinstellungen',
                        'sw': 'Mipangilio ya arifa',
                        'ha': 'Saitunan sanarwa',
}),
                      style: GoogleFonts.notoSans(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: widget.themeConfig.textColor,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.themeConfig.textColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        AppIcons.close,
                        color: widget.themeConfig.textColor.withValues(alpha: 0.7),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Content (mevcut kaydırma alanı)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
              
              // Ana bildirim switch
              _buildSwitchTile(
                DynamicLocalizationHelper.getText({
                  'tr': 'Bildirimleri Aç',
                  'en': 'Enable Notifications',
                  'ar': 'تفعيل الإشعارات',
                  'id': 'Aktifkan Notifikasi',
                  'ur': 'اطلاعات آن کریں',
                  'ms': 'Aktifkan Pemberitahuan',
                  'bn': 'বিজ্ঞপ্তি চালু করুন',
                  'fa': 'فعال‌سازی اعلان‌ها',
                  'fr': 'Activer les notifications',
                  'zh': '开启通知',
                  'ja': '通知を有効にする',
                  'ru': 'Включить уведомления',
                  'de': 'Benachrichtigungen aktivieren',
                  'sw': 'Washa arifa',
                  'ha': 'Kunna sanarwa',
}),
                DynamicLocalizationHelper.getText({
                  'tr': 'Zikir hatırlatıcılarını etkinleştir',
                  'en': 'Enable dhikr reminder notifications',
                  'ar': 'تفعيل إشعارات تذكيرات الذكر',
                  'id': 'Aktifkan notifikasi pengingat zikir',
                  'ur': 'ذکر کی یاد دہانی کی اطلاعات آن کریں',
                  'ms': 'Aktifkan notifikasi peringatan dhikr',
                  'bn': 'জিকির স্মারক বিজ্ঞপ্তি চালু করুন',
                  'fa': 'اعلان‌های یادآور ذکر را فعال کنید',
                  'fr': 'Activer les notifications de rappel de dhikr',
                  'zh': '开启赞念提醒通知',
                  'ja': 'ズィクルリマインダー通知を有効にする',
                  'ru': 'Включить уведомления-напоминания о зикре',
                  'de': 'Dhikr-Erinnerungsbenachrichtigungen aktivieren',
                  'sw': 'Washa arifa za ukumbusho wa dhikr',
                  'ha': 'Kunna sanarwar tunatarwar zikiri',
}),
                _isNotificationEnabled,
                (value) => setState(() => _isNotificationEnabled = value),
              ),
              
              if (_isNotificationEnabled) ...[
                const SizedBox(height: 20),
                
                // Gün seçimi
                Text(
                  DynamicLocalizationHelper.getText({
                    'tr': 'Hatırlatma Günleri',
                    'en': 'Reminder Days',
                    'ar': 'أيام التذكير',
                    'id': 'Hari Pengingat',
                    'ur': 'یاد دہانی کے دن',
                    'ms': 'Hari Peringatan',
                    'bn': 'স্মারকের দিন',
                    'fa': 'روزهای یادآور',
                    'fr': 'Jours de rappel',
                    'zh': '提醒日期',
                    'ja': 'リマインダーの曜日',
                    'ru': 'Дни напоминаний',
                    'de': 'Erinnerungstage',
                    'sw': 'Siku za ukumbusho',
                    'ha': 'Kwanakin tunatarwa',
}),
                  style: GoogleFonts.notoSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: widget.themeConfig.textColor,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDaySelector(),
                
                const SizedBox(height: 24),
                
                // Sabah bildirimi
                _buildNotificationTimeCard(
                  DynamicLocalizationHelper.getText({
                    'tr': 'Sabah Bildirimi',
                    'en': 'Morning Notification',
                    'ar': 'إشعار صباحي',
                    'id': 'Notifikasi Pagi',
                    'ur': 'صبح کی اطلاع',
                    'ms': 'Pemberitahuan Pagi',
                    'bn': 'সকালের বিজ্ঞপ্তি',
                    'fa': 'اعلان صبح',
                    'fr': 'Notification du matin',
                    'zh': '晨间通知',
                    'ja': '朝の通知',
                    'ru': 'Утреннее уведомление',
                    'de': 'Morgenbenachrichtigung',
                    'sw': 'Arifa ya asubuhi',
                    'ha': 'Sanarwar safe',
}),
                  DynamicLocalizationHelper.getText({
                    'tr': 'Sabah zikri hatırlatıcısı',
                    'en': 'Morning dhikr reminder',
                    'ar': 'تذكير ذكر صباحًا',
                    'id': 'Pengingat zikir pagi',
                    'ur': 'صبح کا ذکر یاد دہانی',
                    'ms': 'Peringatan dhikr waktu pagi',
                    'bn': 'সকালের জিকির স্মারক',
                    'fa': 'یادآور ذکر صبح',
                    'fr': 'Rappel de dhikr du matin',
                    'zh': '晨间赞念提醒',
                    'ja': '朝のズィクルリマインダー',
                    'ru': 'Утреннее напоминание о зикре',
                    'de': 'Morgendliche Dhikr-Erinnerung',
                    'sw': 'Kikumbusho cha dhikr ya asubuhi',
                    'ha': 'Tunatarwar zikirin safe',
}),
                  _morningNotification,
                  _morningTime,
                  true,
                ),
                
                const SizedBox(height: 16),
                
                // Akşam bildirimi
                _buildNotificationTimeCard(
                  DynamicLocalizationHelper.getText({
                    'tr': 'Akşam Bildirimi',
                    'en': 'Evening Notification',
                    'ar': 'إشعار مسائي',
                    'id': 'Notifikasi Malam',
                    'ur': 'شام کی اطلاع',
                    'ms': 'Pemberitahuan Petang',
                    'bn': 'সন্ধ্যার বিজ্ঞপ্তি',
                    'fa': 'اعلان عصر',
                    'fr': 'Notification du soir',
                    'zh': '晚间通知',
                    'ja': '夕方の通知',
                    'ru': 'Вечернее уведомление',
                    'de': 'Abendbenachrichtigung',
                    'sw': 'Arifa ya jioni',
                    'ha': 'Sanarwar yamma',
}),
                  DynamicLocalizationHelper.getText({
                    'tr': 'Akşam zikri hatırlatıcısı',
                    'en': 'Evening dhikr reminder',
                    'ar': 'تذكير ذكر مساءً',
                    'id': 'Pengingat zikir malam',
                    'ur': 'شام کا ذکر یاد دہانی',
                    'ms': 'Peringatan dhikr waktu petang',
                    'bn': 'সন্ধ্যার জিকির স্মারক',
                    'fa': 'یادآور ذکر عصر',
                    'fr': 'Rappel de dhikr du soir',
                    'zh': '晚间赞念提醒',
                    'ja': '夕方のズィクルリマインダー',
                    'ru': 'Вечернее напоминание о зикре',
                    'de': 'Abendliche Dhikr-Erinnerung',
                    'sw': 'Kikumbusho cha dhikr ya jioni',
                    'ha': 'Tunatarwar zikirin yamma',
}),
                  _eveningNotification,
                  _eveningTime,
                  false,
                ),
              ],
                  ],
                ),
              ),
            ),
            
            // Test bildirimi butonu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: OutlinedButton.icon(
                onPressed: () async {
                  await _notificationService.requestExactAlarmsPermission();
                  await _notificationService.scheduleTestNotificationInSeconds(10);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          DynamicLocalizationHelper.getText({
                            'tr': '10 saniye sonra test bildirimi gelecek. Uygulamayı kapatıp bekleyin.',
                            'en': 'Test notification in 10 seconds. Minimize app and wait.',
                            'ur': '10 سیکنڈ بعد ٹیسٹ نوٹیفکیشن آئے گا۔ ایپ کو کم سے کم کر کے انتظار کریں۔',
                            'ms': 'Notifikasi ujian dalam 10 saat. Minimumkan aplikasi dan tunggu.',
                            'ar': 'سيصل إشعار تجريبي بعد 10 ثوانٍ. صغّر التطبيق وانتظر.',
                            'id': 'Notifikasi uji akan datang dalam 10 detik. Minimalkan aplikasi dan tunggu.',
                            'bn': '১০ সেকেন্ডে পরীক্ষামূলক বিজ্ঞপ্তি আসবে। অ্যাপ ছোট করে অপেক্ষা করুন।',
                            'fa': 'اعلان آزمایشی تا ۱۰ ثانیه دیگر می‌رسد. برنامه را کوچک کنید و منتظر بمانید.',
                            'fr': 'Une notification de test arrivera dans 10 secondes. Réduisez l\'application et attendez.',
                            'zh': '10 秒后将收到测试通知。请缩小应用并等待。',
                            'ja': '10秒後にテスト通知が届きます。アプリを最小化して待ってください。',
                            'ru': 'Тестовое уведомление придёт через 10 секунд. Сверните приложение и подождите.',
                            'de': 'In 10 Sekunden kommt eine Testbenachrichtigung. App minimieren und warten.',
                            'sw': 'Arifa ya majaribio itakuja baada ya sekunde 10. Punguza programu na usubiri.',
                            'ha': 'Sanarwar gwaji za ta zo cikin daƙiƙa 10. Rage manhaja ka jira.',
}),
                        ),
                      ),
                    );
                  }
                },
                icon: const Icon(AppIcons.reminders, size: 20),
                label: Text(
                  DynamicLocalizationHelper.getText({
                    'tr': 'Bildirimi test et (10 sn)',
                    'en': 'Test notification (10 sec)',
                    'ur': 'نوٹیفکیشن ٹیسٹ کریں (10 سیکنڈ)',
                    'ms': 'Uji pemberitahuan (10 saat)',
                    'ar': 'اختبار الإشعار (10 ث)',
                    'id': 'Uji notifikasi (10 dtk)',
                    'bn': 'পরীক্ষামূলক বিজ্ঞপ্তি (১০ সে.)',
                    'fa': 'اعلان آزمایشی (۱۰ ثانیه)',
                    'fr': 'Tester la notification (10 s)',
                    'zh': '测试通知（10 秒）',
                    'ja': '通知をテスト（10秒）',
                    'ru': 'Проверить уведомление (10 с)',
                    'de': 'Benachrichtigung testen (10 Sek.)',
                    'sw': 'Jaribu arifa (sekunde 10)',
                    'ha': 'Gwada sanarwa (daƙiƙa 10)',
}),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: widget.themeConfig.accentColor,
                  side: BorderSide(color: widget.themeConfig.accentColor),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // İpucu: Bildirimlerin zamanında gelmesi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                DynamicLocalizationHelper.getText({
                  'tr': 'Bildirimlerin zamanında gelmesi için uygulamayı pil optimizasyonundan muaf tutmanız gerekebilir (Ayarlar > Uygulamalar > Tasbih Counter > Pil).',
                  'en': 'For notifications to arrive on time, you may need to disable battery optimization for this app (Settings > Apps > Tasbih Counter > Battery).',
                  'ur': 'اطلاعات وقت پر پہنچنے کے لیے ہو سکتا ہے آپ کو اس ایپ کے لیے بیٹری آپٹیمائزیشن بند کرنی پڑے (ترتیبات > ایپس > Tasbih Counter > بیٹری)۔',
                  'ms': 'Untuk memastikan pemberitahuan sampai tepat pada masanya, anda mungkin perlu mematikan pengoptimuman bateri untuk aplikasi ini (Tetapan > Aplikasi > Tasbih Counter > Bateri).',
                  'ar': 'لكي تصل الإشعارات في وقتها، قد تحتاج إلى إيقاف تحسين البطارية لهذا التطبيق (الإعدادات > التطبيقات > Tasbih Counter > البطارية).',
                  'id': 'Agar notifikasi tiba tepat waktu, Anda mungkin perlu menonaktifkan optimasi baterai untuk aplikasi ini (Pengaturan > Aplikasi > Tasbih Counter > Baterai).',
                  'bn': 'বিজ্ঞপ্তি সময়মতো পেতে এই অ্যাপের ব্যাটারি অপ্টিমাইজেশন বন্ধ করতে হতে পারে (সেটিংস > অ্যাপস > Tasbih Counter > ব্যাটারি)।',
                  'fa': 'برای رسیدن به‌موقع اعلان‌ها، ممکن است لازم باشد بهینه‌سازی باتری این برنامه را خاموش کنید (تنظیمات > برنامه‌ها > Tasbih Counter > باتری).',
                  'fr': 'Pour que les notifications arrivent à l\'heure, vous devrez peut-être désactiver l\'optimisation de la batterie pour cette application (Paramètres > Applications > Tasbih Counter > Batterie).',
                  'zh': '为了让通知准时到达，您可能需要关闭此应用的电池优化（设置 > 应用 > Tasbih Counter > 电池）。',
                  'ja': '通知を定時に受け取るには、このアプリのバッテリー最適化を無効にする必要がある場合があります（設定 > アプリ > Tasbih Counter > バッテリー）。',
                  'ru': 'Чтобы уведомления приходили вовремя, может потребоваться отключить оптимизацию батареи для этого приложения (Настройки > Приложения > Tasbih Counter > Батарея).',
                  'de': 'Damit Benachrichtigungen pünktlich ankommen, müssen Sie die Akku-Optimierung für diese App möglicherweise deaktivieren (Einstellungen > Apps > Tasbih Counter > Akku).',
                  'sw': 'Ili arifa zifike kwa wakati, huenda ukahitaji kuzima uboreshaji wa betri kwa programu hii (Mipangilio > Programu > Tasbih Counter > Betri).',
                  'ha': 'Don sanarwa su zo a kan lokaci, kana iya bukatar kashe inganta baturi na wannan manhaja (Saituna > Manhajoji > Tasbih Counter > Baturi).',
}),
                style: GoogleFonts.notoSans(fontSize: 12, color: widget.themeConfig.textColor.withValues(alpha: 0.8)),
              ),
            ),
            const SizedBox(height: 12),
            // Bottom buttons (daha az dikey padding)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: _buildButton(
                      widget.localizations.cancel,
                      () => Navigator.pop(context),
                      isSecondary: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildButton(
                      widget.localizations.save,
                      () async {
                        await _saveSettings();
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.themeConfig.textColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.notoSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: widget.themeConfig.textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.notoSans(
                    fontSize: 12,
                    color: widget.themeConfig.textColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: widget.themeConfig.accentColor,
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    final fullDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final dayIds = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
    
    return Wrap(
      spacing: 8,
      children: List.generate(7, (index) {
        final day = fullDays[index];
        final shortDay = widget.localizations.translate(dayIds[index]);
        final isSelected = _selectedDays.contains(day);
        
        return GestureDetector(
          onTap: () => _toggleDay(day),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected ? widget.themeConfig.accentColor : widget.themeConfig.textColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? widget.themeConfig.accentColor : widget.themeConfig.textColor.withValues(alpha: 0.3),
              ),
            ),
            child: Center(
              child: Text(
                shortDay,
                style: GoogleFonts.notoSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? widget.themeConfig.textColor : widget.themeConfig.textColor.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildNotificationTimeCard(
    String title,
    String subtitle,
    bool isEnabled,
    TimeOfDay time,
    bool isMorning,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.themeConfig.textColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.notoSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: widget.themeConfig.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.notoSans(
                        fontSize: 12,
                        color: widget.themeConfig.textColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isEnabled,
                onChanged: (value) {
                  setState(() {
                    if (isMorning) {
                      _morningNotification = value;
                    } else {
                      _eveningNotification = value;
                    }
                  });
                },
                activeThumbColor: widget.themeConfig.accentColor,
              ),
            ],
          ),
          if (isEnabled) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => _selectTime(isMorning: isMorning),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.themeConfig.accentColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      AppIcons.schedule,
                      color: widget.themeConfig.accentColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      time.format(context),
                      style: GoogleFonts.notoSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: widget.themeConfig.accentColor,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      AppIcons.edit,
                      color: widget.themeConfig.accentColor,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed, {bool isSecondary = false}) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        gradient: isSecondary 
            ? LinearGradient(
                colors: [
                  widget.themeConfig.textColor.withValues(alpha: 0.2),
                  widget.themeConfig.textColor.withValues(alpha: 0.1),
                ],
              )
            : widget.themeConfig.buttonGradient,
        borderRadius: BorderRadius.circular(12),
        border: isSecondary 
            ? Border.all(color: widget.themeConfig.textColor.withValues(alpha: 0.3))
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Center(
            child: Text(
              text,
              style: GoogleFonts.notoSans(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isSecondary
                    ? widget.themeConfig.textColor
                    : (widget.themeConfig.buttonGradient.colors.first.computeLuminance() > 0.55
                        ? widget.themeConfig.textColor
                        : Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

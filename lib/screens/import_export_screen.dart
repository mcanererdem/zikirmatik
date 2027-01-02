import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import '../models/theme_model.dart';
import '../ui/calm_style.dart';
import '../ui/theme_atmosphere.dart';
import '../utils/app_version.dart';
import '../utils/localizations.dart';
import '../utils/dynamic_localization_helper.dart';

class ImportExportScreen extends StatefulWidget {
  final ThemeConfig themeConfig;
  final AppLocalizations localizations;
  final String currentUserId;

  const ImportExportScreen({
    super.key,
    required this.themeConfig,
    required this.localizations,
    required this.currentUserId,
  });

  @override
  State<ImportExportScreen> createState() => _ImportExportScreenState();
}

class _ImportExportScreenState extends State<ImportExportScreen> {
  bool _isExporting = false;
  bool _isImporting = false;
  String _statusMessage = '';
  static const int _maxImportBytes = 1024 * 1024; // 1MB

  @override
  Widget build(BuildContext context) {
    final importExportTitle = DynamicLocalizationHelper.getText({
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
    });
    return Scaffold(
      backgroundColor: widget.themeConfig.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: widget.themeConfig.textColor,
        iconTheme: IconThemeData(color: widget.themeConfig.textColor),
        title: Text(
          importExportTitle,
          style: ThemeAtmosphere.titleStyle(
            widget.themeConfig,
            weight: FontWeight.w700,
            text: importExportTitle,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: widget.themeConfig.textColor,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(22),
          child: ThemeHeaderMotif(theme: widget.themeConfig),
        ),
      ),
      body: Container(
        decoration: ThemeAtmosphere.decoration(widget.themeConfig, context),
        child: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.themeConfig.accentColor.withValues(alpha: 0.2),
                    widget.themeConfig.accentColor.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.themeConfig.accentColor.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DynamicLocalizationHelper.getText({
                      'tr': 'Veri Yedekleme',
                      'en': 'Data Backup',
                      'ar': 'نسخ احتياطي للبيانات',
                      'id': 'Cadangan Data',
                      'ur': 'ڈیٹا بیک اپ',
                      'bn': 'ডেটা ব্যাকআপ',
                      'ms': 'Sandaran Data',
                      'fa': 'پشتیبان‌گیری داده',
                      'fr': 'Sauvegarde des données',
                      'zh': '数据备份',
                      'ja': 'データバックアップ',
                      'ru': 'Резервная копия',
                      'de': 'Datensicherung',
                      'sw': 'Hifadhi ya Data',
                      'ha': 'Ajiye Bayanai',
                    }),
                    style: GoogleFonts.notoSans(
                      color: widget.themeConfig.textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    DynamicLocalizationHelper.getText({
                      'tr': 'Zikir sayılarınızı, kupalarınızı ve ayarlarınızı yedekleyebilir veya geri yükleyebilirsiniz. Verileriniz JSON formatında saklanır.',
                      'en': 'You can backup or restore your dhikr counts, trophies and settings. Your data is saved in JSON format.',
                      'ar': 'يمكنك نسخ احتياطي أو استعادة عدد الذكر والجوائز والإعدادات. يتم حفظ بياناتك بتنسيق JSON.',
                      'id': 'Anda dapat mencadangkan atau memulih hitungan dhikr, piala, dan pengaturan. Data disimpan dalam format JSON.',
                      'zh': '您可以备份或恢复赞念数、奖杯和设置。数据以 JSON 格式保存。',
                      'ja': 'ズィクル数、トロフィー、設定をバックアップまたは復元できます。データはJSON形式で保存されます。',
                      'ru': 'Можно создавать резервные копии или восстанавливать зикры, трофеи и настройки. Данные сохраняются в формате JSON.',
                      'de': 'Sie können Dhikr-Zählungen, Trophäen und Einstellungen sichern oder wiederherstellen. Daten werden im JSON-Format gespeichert.',
                      'fr': 'Vous pouvez sauvegarder ou restaurer compteurs, trophées et paramètres. Les données sont enregistrées au format JSON.',
                      'ur': 'آپ اپنے ذکر کی تعداد، ٹرافیاں اور ترتیبات کا بیک اپ یا بحالی کر سکتے ہیں۔ آپ کا ڈیٹا JSON شکل میں محفوظ ہوتا ہے۔',
                      'bn': 'আপনি জিকির সংখ্যা, ট্রফি ও সেটিংসের ব্যাকআপ বা পুনরুদ্ধার করতে পারেন। আপনার ডেটা JSON বিন্যাসে সংরক্ষিত হয়।',
                      'ms': 'Anda boleh membuat sandaran atau memulihkan kiraan zikir, piala dan tetapan. Data anda disimpan dalam format JSON.',
                      'fa': 'می‌توانید از شمار ذکر، جام‌ها و تنظیمات پشتیبان بگیرید یا بازیابی کنید. داده‌های شما در قالب JSON ذخیره می‌شود.',
                      'sw': 'Unaweza kuhifadhi au kurejesha idadi ya dhikr, tuzo na mipangilio. Data yako imehifadhiwa katika muundo wa JSON.',
                      'ha': 'Za ka iya yin ajiya ko maido da adadin zikiri, kofuna da saituna. Ana adana bayananka a tsarin JSON.',
}),
                    style: GoogleFonts.notoSans(
                      color: widget.themeConfig.textColor.withValues(alpha: 0.8),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Dışa Aktar
            _buildExportSection(),
            
            const SizedBox(height: 30),
            
            // İçe Aktar
            _buildImportSection(),
            
            const SizedBox(height: 30),
            
            // Durum Mesajı
            if (_statusMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.themeConfig.textColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.themeConfig.textColor.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  _statusMessage,
                  style: GoogleFonts.notoSans(
                    color: widget.themeConfig.textColor,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildExportSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.themeConfig.textColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.themeConfig.textColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.upload_file,
                color: widget.themeConfig.accentColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                DynamicLocalizationHelper.getText({
                  'tr': 'Dışa Aktar',
                  'en': 'Export',
                  'ar': 'تصدير',
                  'id': 'Ekspor',
                  'zh': '导出',
                  'ja': 'エクスポート',
                  'ru': 'Экспорт',
                  'de': 'Exportieren',
                  'fr': 'Exporter',
                  'ur': 'برآمد',
                  'bn': 'রপ্তানি',
                  'ms': 'Eksport',
                  'fa': 'خروجی',
                  'sw': 'Hamisha',
                  'ha': 'Fitar',
}),
                style: GoogleFonts.notoSans(
                  color: widget.themeConfig.textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            DynamicLocalizationHelper.getText({
              'tr': 'Tüm verilerinizi JSON dosyası olarak dışa aktarın.',
              'en': 'Export all your data as a JSON file.',
              'ar': 'تصدير جميع بياناتك كملف JSON.',
              'id': 'Ekspor semua data Anda sebagai file JSON.',
              'zh': '将所有数据导出为 JSON 文件。',
              'ja': 'すべてのデータをJSONファイルとしてエクスポートします。',
              'ru': 'Экспортируйте все данные в файл JSON.',
              'de': 'Exportieren Sie alle Daten als JSON-Datei.',
              'fr': 'Exportez toutes vos données en fichier JSON.',
              'ur': 'اپنا تمام ڈیٹا JSON فائل کے طور پر برآمد کریں۔',
              'bn': 'আপনার সব ডেটা JSON ফাইল হিসেবে রপ্তানি করুন।',
              'ms': 'Eksport semua data anda sebagai fail JSON.',
              'fa': 'همه داده‌های خود را به‌صورت پرونده JSON خروجی بگیرید.',
              'sw': 'Hamisha data yako yote kama faili la JSON.',
              'ha': 'Fitar da duk bayananka a matsayin fayil ɗin JSON.',
}),
            style: GoogleFonts.notoSans(
              color: widget.themeConfig.textColor.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isExporting ? null : _exportData,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.themeConfig.accentColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isExporting
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(widget.themeConfig.textColor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          DynamicLocalizationHelper.getText({
                            'tr': 'Dışa Aktarılıyor...',
                            'en': 'Exporting...',
                            'ar': 'جاري التصدير...',
                            'id': 'Mengekspor...',
                            'zh': '导出中...',
                            'ja': 'エクスポート中...',
                            'ru': 'Экспорт...',
                            'de': 'Exportieren...',
                            'fr': 'Exportation...',
                            'ur': 'برآمد ہو رہا ہے...',
                            'bn': 'রপ্তানি হচ্ছে...',
                            'ms': 'Mengeksport...',
                            'fa': 'در حال خروجی...',
                            'sw': 'Inahamisha...',
                            'ha': 'Ana fitarwa...',
}),
                          style: GoogleFonts.notoSans(
                            color: widget.themeConfig.textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      DynamicLocalizationHelper.getText({
                        'tr': 'Dışa Aktar',
                        'en': 'Export',
                        'ar': 'تصدير',
                        'id': 'Ekspor',
                        'zh': '导出',
                        'ja': 'エクスポート',
                        'ru': 'Экспорт',
                        'de': 'Exportieren',
                        'fr': 'Exporter',
                        'ur': 'برآمد',
                        'bn': 'রপ্তানি',
                        'ms': 'Eksport',
                        'fa': 'خروجی',
                        'sw': 'Hamisha',
                        'ha': 'Fitar',
}),
                      style: GoogleFonts.notoSans(
                        color: widget.themeConfig.textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isExporting ? null : _exportToDownloads,
              icon: const Icon(Icons.folder_outlined, size: 20),
              style: OutlinedButton.styleFrom(
                foregroundColor: widget.themeConfig.accentColor,
                side: BorderSide(color: widget.themeConfig.accentColor),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              label: Text(
                DynamicLocalizationHelper.getText({
                  'tr': 'İndirilenler\'e kaydet',
                  'en': 'Save to Downloads',
                  'ar': 'حفظ في التنزيلات',
                  'id': 'Simpan ke Unduhan',
                  'zh': '保存到下载',
                  'ja': 'ダウンロードに保存',
                  'ru': 'Сохранить в Загрузки',
                  'de': 'In Downloads speichern',
                  'fr': 'Enregistrer dans Téléchargements',
                  'ur': 'ڈاؤن لوڈز میں محفوظ کریں',
                  'bn': 'ডাউনলোডে সংরক্ষণ করুন',
                  'ms': 'Simpan ke Muat Turun',
                  'fa': 'ذخیره در دانلودها',
                  'sw': 'Hifadhi kwenye Vipakuliwa',
                  'ha': 'Ajiye a Zazzagewa',
}),
                style: GoogleFonts.notoSans(
                  color: widget.themeConfig.accentColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImportSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.themeConfig.textColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.themeConfig.textColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.download,
                color: widget.themeConfig.accentColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                widget.localizations.import,
                style: GoogleFonts.notoSans(
                  color: widget.themeConfig.textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            DynamicLocalizationHelper.getText({
              'tr': 'Önceki yedeklemelerinizi geri yükleyin.',
              'en': 'Restore your previous backups.',
              'ar': 'استعد النسخ الاحتياطية السابقة.',
              'id': 'Pulihkan cadangan Anda sebelumnya.',
              'ur': 'اپنی پچھلی بیک اپ بحال کریں۔',
              'bn': 'আপনার আগের ব্যাকআপ পুনরুদ্ধার করুন।',
              'ms': 'Pulihkan sandaran anda sebelum ini.',
              'fa': 'پشتیبان‌های قبلی را بازیابی کنید.',
              'fr': 'Restaurer vos sauvegardes précédentes.',
              'zh': '恢复您之前的备份。',
              'ja': '以前のバックアップを復元します。',
              'ru': 'Восстановите предыдущие резервные копии.',
              'de': 'Stellen Sie frühere Sicherungen wieder her.',
              'sw': 'Rejesha nakala zako za awali.',
              'ha': 'Maido backup ɗinku na baya.',
            }),
            style: GoogleFonts.notoSans(
              color: widget.themeConfig.textColor.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isImporting ? null : _importData,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.themeConfig.accentColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isImporting
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(widget.themeConfig.textColor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          DynamicLocalizationHelper.getText({
                            'tr': 'İçe Aktarılıyor...',
                            'en': 'Importing...',
                            'ar': 'جاري الاستيراد...',
                            'id': 'Mengimpor...',
                            'ur': 'درآمد ہو رہا ہے...',
                            'bn': 'আমদানি করা হচ্ছে...',
                            'ms': 'Mengimport...',
                            'fa': 'در حال وارد کردن...',
                            'fr': 'Importation...',
                            'zh': '导入中...',
                            'ja': 'インポート中...',
                            'ru': 'Импорт...',
                            'de': 'Importieren...',
                            'sw': 'Inapakia...',
                            'ha': 'Ana shigarwa...',
                          }),
                          style: GoogleFonts.notoSans(
                            color: widget.themeConfig.textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      widget.localizations.import,
                      style: GoogleFonts.notoSans(
                        color: widget.themeConfig.textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  String _msg(String key, [String? param]) {
    final messages = {
      'export_no_folder': {'tr': 'Dosya klasörüne erişilemedi', 'en': 'Could not access folder', 'ar': 'تعذر الوصول إلى المجلد', 'zh': '无法访问文件夹', 'ja': 'フォルダにアクセスできません', 'ru': 'Не удалось получить доступ к папке', 'de': 'Ordner nicht erreichbar',
              'id': 'Tidak dapat mengakses folder',
              'ur': 'فولڈر تک رسائی نہیں ہو سکی',
              'bn': 'ফোল্ডারে প্রবেশ করা যায়নি',
              'ms': 'Tidak dapat mengakses folder',
              'fa': 'دسترسی به پوشه ممکن نشد',
              'fr': 'Impossible d\'accéder au dossier',
              'sw': 'Imeshindikana kufikia folda',
              'ha': 'An kasa shiga babban fayil',
},
      'export_write_error': {'tr': 'Dosya yazma hatası', 'en': 'File write error', 'ar': 'خطأ في كتابة الملف', 'zh': '文件写入错误', 'ja': 'ファイル書き込みエラー', 'ru': 'Ошибка записи файла', 'de': 'Fehler beim Schreiben',
              'id': 'Kesalahan tulis berkas',
              'ur': 'فائل لکھنے میں خرابی',
              'bn': 'ফাইল লেখার ত্রুটি',
              'ms': 'Ralat tulis fail',
              'fa': 'خطای نوشتن پرونده',
              'fr': 'Erreur d\'écriture du fichier',
              'sw': 'Hitilafu ya kuandika faili',
              'ha': 'Kuskuren rubuta fayil',
},
      'export_success': {'tr': 'Veriler dışa aktarıldı. Paylaş menüsünden dosyayı İndirilenler\'e veya başka bir yere kaydedebilirsiniz.', 'en': 'Export ready. Use the share menu to save the file to Downloads or elsewhere.', 'ar': 'تم التصدير. استخدم قائمة المشاركة لحفظ الملف في التنزيلات أو مكان آخر.', 'zh': '导出完成。请通过分享菜单将文件保存到“下载”或其他位置。', 'ja': 'エクスポート完了。共有メニューからファイルをダウンロードなどに保存できます。', 'ru': 'Экспорт готов. Используйте меню «Поделиться», чтобы сохранить файл в «Загрузки» или другое место.', 'de': 'Export fertig. Nutzen Sie das Teilen-Menü, um die Datei in Downloads oder anderswo zu speichern.',
              'id': 'Ekspor siap. Gunakan menu bagikan untuk menyimpan berkas ke Unduhan atau tempat lain.',
              'ur': 'برآمد تیار ہے۔ فائل کو ڈاؤن لوڈز یا کسی اور جگہ محفوظ کرنے کے لیے شیئر مینو استعمال کریں۔',
              'bn': 'রপ্তানি প্রস্তুত। ফাইলটি ডাউনলোড বা অন্য কোথাও সংরক্ষণ করতে শেয়ার মেনু ব্যবহার করুন।',
              'ms': 'Eksport sedia. Gunakan menu kongsi untuk menyimpan fail ke Muat Turun atau tempat lain.',
              'fa': 'خروجی آماده است. برای ذخیره پرونده در دانلودها یا جای دیگر از منوی اشتراک استفاده کنید.',
              'fr': 'Export prêt. Utilisez le menu de partage pour enregistrer le fichier dans Téléchargements ou ailleurs.',
              'sw': 'Hamisho liko tayari. Tumia menyu ya kushiriki ili kuhifadhi faili kwenye Vipakuliwa au mahali pengine.',
              'ha': 'Fitarwa a shirye take. Yi amfani da menu na rabawa don ajiye fayil a Zazzagewa ko wani wuri.',
},
      'export_error': {'tr': 'Dışa aktarım hatası', 'en': 'Export error', 'ar': 'خطأ في التصدير', 'zh': '导出错误', 'ja': 'エクスポートエラー', 'ru': 'Ошибка экспорта', 'de': 'Exportfehler',
              'id': 'Kesalahan ekspor',
              'ur': 'برآمد میں خرابی',
              'bn': 'রপ্তানিতে ত্রুটি',
              'ms': 'Ralat eksport',
              'fa': 'خطای خروجی',
              'fr': 'Erreur d\'exportation',
              'sw': 'Hitilafu ya kuhamisha',
              'ha': 'Kuskuren fitarwa',
},
      'import_success': {'tr': 'Veriler başarıyla içe aktarıldı', 'en': 'Data imported successfully', 'ar': 'تم استيراد البيانات بنجاح', 'zh': '数据导入成功', 'ja': 'データをインポートしました', 'ru': 'Данные успешно импортированы', 'de': 'Daten erfolgreich importiert',
              'id': 'Data berhasil diimpor',
              'ur': 'ڈیٹا کامیابی سے درآمد ہوا',
              'bn': 'ডেটা সফলভাবে আমদানি হয়েছে',
              'ms': 'Data berjaya diimport',
              'fa': 'داده‌ها با موفقیت وارد شد',
              'fr': 'Données importées avec succès',
              'sw': 'Data imeingizwa',
              'ha': 'An shigo da bayanai cikin nasara',
},
      'import_no_file': {'tr': 'Dosya seçilmedi', 'en': 'No file selected', 'ar': 'لم يتم اختيار ملف', 'zh': '未选择文件', 'ja': 'ファイルが選択されていません', 'ru': 'Файл не выбран', 'de': 'Keine Datei ausgewählt',
              'id': 'Tidak ada berkas dipilih',
              'ur': 'کوئی فائل منتخب نہیں',
              'bn': 'কোনো ফাইল নির্বাচিত হয়নি',
              'ms': 'Tiada fail dipilih',
              'fa': 'پرونده‌ای انتخاب نشد',
              'fr': 'Aucun fichier sélectionné',
              'sw': 'Hakuna faili lililochaguliwa',
              'ha': 'Ba a zaɓi fayil ba',
},
      'import_error': {'tr': 'İçe aktarım hatası', 'en': 'Import error', 'ar': 'خطأ في الاستيراد', 'zh': '导入错误', 'ja': 'インポートエラー', 'ru': 'Ошибка импорта', 'de': 'Importfehler',
              'id': 'Kesalahan impor',
              'ur': 'درآمد میں خرابی',
              'bn': 'আমদানিতে ত্রুটি',
              'ms': 'Ralat import',
              'fa': 'خطای ورود',
              'fr': 'Erreur d\'importation',
              'sw': 'Hitilafu ya kuleta',
              'ha': 'Kuskuren shigo da bayanai',
},
    };
    final text = DynamicLocalizationHelper.getText(messages[key] ?? {'en': key});
    return param != null ? '$text: $param' : text;
  }

  Future<void> _exportData() async {
    setState(() {
      _isExporting = true;
      _statusMessage = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'userId': widget.currentUserId,
        'exportDate': DateTime.now().toIso8601String(),
        'appVersion': await currentAppVersion(),
        'data': {
          'zikirCounts': {
            'total_zikrs': prefs.getInt('total_zikrs_${widget.currentUserId}') ?? 0,
            'current_count': prefs.getInt('current_count') ?? 0,
            'last_zikr_date': prefs.getString('last_zikr_date_${widget.currentUserId}'),
          },
          'achievements': {
            'bronze_kupa_unlocked': prefs.getBool('bronze_kupa_unlocked_${widget.currentUserId}') ?? false,
            'silver_kupa_unlocked': prefs.getBool('silver_kupa_unlocked_${widget.currentUserId}') ?? false,
            'gold_kupa_unlocked': prefs.getBool('gold_kupa_unlocked_${widget.currentUserId}') ?? false,
            'diamond_kupa_unlocked': prefs.getBool('diamond_kupa_unlocked_${widget.currentUserId}') ?? false,
            'platinum_kupa_unlocked': prefs.getBool('platinum_kupa_unlocked_${widget.currentUserId}') ?? false,
          },
          'settings': {
            'theme': prefs.getString('theme_id') ?? prefs.getString('theme') ?? 'calm',
            'language': prefs.getString('language_code') ?? prefs.getString('language') ?? 'tr',
            'vibration': prefs.getBool('vibration_enabled') ?? prefs.getBool('vibration') ?? true,
            'sound': prefs.getBool('sound_enabled') ?? prefs.getBool('sound') ?? true,
            'confetti': prefs.getBool('confetti_enabled') ?? prefs.getBool('confetti') ?? true,
            'reminder': prefs.getBool('reminder_enabled') ?? false,
            'tts': prefs.getBool('tts_enabled') ?? false,
          },
        },
      };
      final payloadString = jsonEncode(payload);
      final exportData = {
        ...payload,
        'checksum': sha256.convert(utf8.encode(payloadString)).toString(),
      };

      // Geçici dizine yaz, sonra paylaş menüsü ile kullanıcı İndirilenler'e veya istediği yere kaydetsin
      final dir = await getTemporaryDirectory();
      final fileName = 'zikirmatik_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('${dir.path}/$fileName');

      await file.writeAsString(jsonEncode(exportData));
      debugPrint('✅ Export file created: ${file.path}');

      final shareText = DynamicLocalizationHelper.getText({
        'tr': 'Zikirmatik yedek dosyam. İndirilenler\'e veya istediğiniz yere kaydedebilirsiniz.',
        'en': 'My Zikirmatik backup. You can save it to Downloads or anywhere you like.',
        'zh': 'Zikirmatik 备份文件，可保存到“下载”或任意位置。',
        'ja': 'Zikirmatikのバックアップです。ダウンロードなどに保存できます。',
        'ru': 'Резервная копия Zikirmatik. Сохраните в «Загрузки» или в любое место.',
        'de': 'Meine Zikirmatik-Sicherung. In Downloads oder anderswo speichern.',
        'ar': 'نسختي الاحتياطية من Zikirmatik. يمكنك حفظها في التنزيلات أو أي مكان تريده.',
        'id': 'Cadangan Zikirmatik saya. Anda dapat menyimpannya ke Unduhan atau di mana saja.',
        'ur': 'میرا Zikirmatik بیک اپ۔ آپ اسے ڈاؤن لوڈز یا جہاں چاہیں محفوظ کر سکتے ہیں۔',
        'bn': 'আমার Zikirmatik ব্যাকআপ। আপনি এটি ডাউনলোড বা যেকোনো জায়গায় সংরক্ষণ করতে পারেন।',
        'ms': 'Sandaran Zikirmatik saya. Anda boleh menyimpannya ke Muat Turun atau di mana-mana sahaja.',
        'fa': 'پشتیبان Zikirmatik من. می‌توانید آن را در دانلودها یا هر جای دلخواه ذخیره کنید.',
        'fr': 'Ma sauvegarde Zikirmatik. Vous pouvez l\'enregistrer dans Téléchargements ou où vous voulez.',
        'sw': 'Hifadhi rudufu yangu ya Zikirmatik. Unaweza kuihifadhi kwenye Vipakuliwa au popote unapotaka.',
        'ha': 'Ajiyata ta Zikirmatik. Za ka iya ajiye ta a Zazzagewa ko inda kake so.',
});
      await Share.shareXFiles([XFile(file.path)], text: shareText);

      if (mounted) {
        setState(() {
          _statusMessage = '✅ ${_msg('export_success')}';
        });
      }
    } catch (e) {
      debugPrint('❌ Export error: $e');
      if (mounted) {
        setState(() {
          _statusMessage = '❌ ${_msg('export_write_error')}: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _exportToDownloads() async {
    setState(() {
      _isExporting = true;
      _statusMessage = '';
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'userId': widget.currentUserId,
        'exportDate': DateTime.now().toIso8601String(),
        'appVersion': await currentAppVersion(),
        'data': {
          'zikirCounts': {
            'total_zikrs': prefs.getInt('total_zikrs_${widget.currentUserId}') ?? 0,
            'current_count': prefs.getInt('current_count') ?? 0,
            'last_zikr_date': prefs.getString('last_zikr_date_${widget.currentUserId}'),
          },
          'achievements': {
            'bronze_kupa_unlocked': prefs.getBool('bronze_kupa_unlocked_${widget.currentUserId}') ?? false,
            'silver_kupa_unlocked': prefs.getBool('silver_kupa_unlocked_${widget.currentUserId}') ?? false,
            'gold_kupa_unlocked': prefs.getBool('gold_kupa_unlocked_${widget.currentUserId}') ?? false,
            'diamond_kupa_unlocked': prefs.getBool('diamond_kupa_unlocked_${widget.currentUserId}') ?? false,
            'platinum_kupa_unlocked': prefs.getBool('platinum_kupa_unlocked_${widget.currentUserId}') ?? false,
          },
          'settings': {
            'theme': prefs.getString('theme_id') ?? prefs.getString('theme') ?? 'calm',
            'language': prefs.getString('language_code') ?? prefs.getString('language') ?? 'tr',
            'vibration': prefs.getBool('vibration_enabled') ?? prefs.getBool('vibration') ?? true,
            'sound': prefs.getBool('sound_enabled') ?? prefs.getBool('sound') ?? true,
            'confetti': prefs.getBool('confetti_enabled') ?? prefs.getBool('confetti') ?? true,
            'reminder': prefs.getBool('reminder_enabled') ?? false,
            'tts': prefs.getBool('tts_enabled') ?? false,
          },
        },
      };
      final payloadString = jsonEncode(payload);
      final exportData = {
        ...payload,
        'checksum': sha256.convert(utf8.encode(payloadString)).toString(),
      };
      final fileName = 'zikirmatik_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final bytes = Uint8List.fromList(utf8.encode(jsonEncode(exportData)));
      final path = await FilePicker.platform.saveFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: bytes,
        fileName: fileName,
      );
      if (mounted) {
        setState(() {
          _statusMessage = path != null && path.isNotEmpty
              ? '✅ ${DynamicLocalizationHelper.getText({'tr': 'Dosya kaydedildi.', 'en': 'File saved.', 'ar': 'تم حفظ الملف.', 'id': 'File disimpan.', 'zh': '文件已保存。', 'ja': 'ファイルを保存しました。', 'ru': 'Файл сохранён.', 'de': 'Datei gespeichert.', 'fr': 'Fichier enregistré.',
              'ur': 'فائل محفوظ ہو گئی۔',
              'bn': 'ফাইল সংরক্ষিত হয়েছে।',
              'ms': 'Fail disimpan.',
              'fa': 'پرونده ذخیره شد.',
              'sw': 'Faili limehifadhiwa.',
              'ha': 'An adana fayil.',
})}'
              : '';
        });
        if (path != null && path.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            CalmStyle.snackBar(
              widget.themeConfig,
              content: Text(
                DynamicLocalizationHelper.getText({
                  'tr': 'Yedek İndirilenler\'e (veya seçtiğiniz konuma) kaydedildi.',
                  'en': 'Backup saved to Downloads (or your chosen location).',
                  'ar': 'تم حفظ النسخة الاحتياطية في التنزيلات.',
                  'id': 'Cadangan disimpan ke Unduhan.',
                  'zh': '备份已保存到下载。',
                  'ja': 'バックアップをダウンロードに保存しました。',
                  'ru': 'Резервная копия сохранена в Загрузки.',
                  'de': 'Sicherung in Downloads gespeichert.',
                  'fr': 'Sauvegarde enregistrée dans Téléchargements.',
                  'ur': 'بیک اپ ڈاؤن لوڈز (یا آپ کی منتخب جگہ) میں محفوظ ہو گیا۔',
                  'bn': 'ব্যাকআপ ডাউনলোডে (বা আপনার বেছে নেওয়া স্থানে) সংরক্ষিত হয়েছে।',
                  'ms': 'Sandaran disimpan ke Muat Turun (atau lokasi pilihan anda).',
                  'fa': 'پشتیبان در دانلودها (یا محل انتخابی شما) ذخیره شد.',
                  'sw': 'Hifadhi rudufu imehifadhiwa kwenye Vipakuliwa (au mahali ulipochagua).',
                  'ha': 'An adana ajiya a Zazzagewa (ko wurin da ka zaɓa).',
                }),
              ),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Export to Downloads error: $e');
      if (mounted) {
        setState(() {
          _statusMessage = '❌ ${DynamicLocalizationHelper.getText({'tr': 'Kaydetme hatası', 'en': 'Save error', 'ar': 'خطأ في الحفظ', 'id': 'Kesalahan menyimpan', 'zh': '保存错误', 'ja': '保存エラー', 'ru': 'Ошибка сохранения', 'de': 'Speicherfehler', 'fr': 'Erreur d\'enregistrement',
              'ur': 'محفوظ کرنے میں خرابی',
              'bn': 'সংরক্ষণে ত্রুটি',
              'ms': 'Ralat simpan',
              'fa': 'خطای ذخیره',
              'sw': 'Hitilafu ya kuhifadhi',
              'ha': 'Kuskuren ajiya',
})}: $e';
        });
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _importData() async {
    setState(() {
      _isImporting = true;
      _statusMessage = '';
    });

    try {
      // Downloads klasöründen dosya seç (Android için)
      Directory? initialDirectory;
      if (Platform.isAndroid) {
        initialDirectory = Directory('/storage/emulated/0/Download');
        
        // Downloads klasörü var mı kontrol et
        if (!await initialDirectory.exists()) {
          initialDirectory = await getApplicationDocumentsDirectory();
        }
      } else {
        initialDirectory = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      }

      // FilePicker ile dosya seç
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        initialDirectory: initialDirectory.path,
      );

      if (result != null && result.files.first.path != null) {
        final file = File(result.files.first.path!);
        final fileSize = await file.length();
        if (fileSize > _maxImportBytes) {
          if (mounted) {
            setState(() {
              _statusMessage = '❌ ${DynamicLocalizationHelper.getText({
                'tr': 'Dosya çok büyük. En fazla 1MB destekleniyor.',
                'en': 'File too large. Maximum supported size is 1MB.',
                'ar': 'الملف كبير جدًا. الحد الأقصى المدعوم هو 1MB.',
                'id': 'Berkas terlalu besar. Ukuran maksimum yang didukung adalah 1MB.',
                'ur': 'فائل بہت بڑی ہے۔ زیادہ سے زیادہ سائز 1MB ہے۔',
                'bn': 'ফাইল খুব বড়। সর্বোচ্চ আকার ১MB।',
                'ms': 'Fail terlalu besar. Saiz maksimum yang disokong ialah 1MB.',
                'fa': 'پرونده خیلی بزرگ است. حداکثر اندازه پشتیبانی‌شده ۱ مگابایت است.',
                'fr': 'Fichier trop volumineux. La taille maximale prise en charge est de 1 Mo.',
                'zh': '文件过大。最大支持 1MB。',
                'ja': 'ファイルが大きすぎます。対応する最大サイズは 1MB です。',
                'ru': 'Файл слишком большой. Максимальный размер — 1 МБ.',
                'de': 'Datei zu groß. Die maximal unterstützte Größe beträgt 1 MB.',
                'sw': 'Faili ni kubwa mno. Ukubwa wa juu unaoruhusiwa ni 1MB.',
                'ha': 'Fayil ya yi girma sosai. Iyakar girma da ake tallafawa ita ce 1MB.',
})}';
            });
          }
          return;
        }
        final content = await file.readAsString();
        
        debugPrint('📁 Importing from: ${file.path}');
        
        // JSON verisini parse et
        final importData = jsonDecode(content);
        final validationError = _validateImportData(importData);
        if (validationError != null) {
          if (mounted) {
            setState(() => _statusMessage = '❌ $validationError');
          }
          return;
        }
        
        // Verileri SharedPreferences'a atomik şekilde kaydet
        final prefs = await SharedPreferences.getInstance();
        final data = importData['data'];
        final zikirCounts = data['zikirCounts'] as Map<String, dynamic>;
        final achievements = data['achievements'] as Map<String, dynamic>;
        final settings = data['settings'] as Map<String, dynamic>;
        
        final writes = <Future<bool>>[];
        writes.add(
          prefs.setInt('total_zikrs_${widget.currentUserId}', _safeInt(zikirCounts['total_zikrs'], max: 100000000)),
        );
        writes.add(
          prefs.setInt('current_count', _safeInt(zikirCounts['current_count'], max: 100000000)),
        );
        final lastDate = zikirCounts['last_zikr_date']?.toString();
        if (lastDate != null && lastDate.isNotEmpty) {
          writes.add(prefs.setString('last_zikr_date_${widget.currentUserId}', lastDate));
        }
        
        writes.add(prefs.setBool('bronze_kupa_unlocked_${widget.currentUserId}', _safeBool(achievements['bronze_kupa_unlocked'])));
        writes.add(prefs.setBool('silver_kupa_unlocked_${widget.currentUserId}', _safeBool(achievements['silver_kupa_unlocked'])));
        writes.add(prefs.setBool('gold_kupa_unlocked_${widget.currentUserId}', _safeBool(achievements['gold_kupa_unlocked'])));
        writes.add(prefs.setBool('diamond_kupa_unlocked_${widget.currentUserId}', _safeBool(achievements['diamond_kupa_unlocked'])));
        writes.add(prefs.setBool('platinum_kupa_unlocked_${widget.currentUserId}', _safeBool(achievements['platinum_kupa_unlocked'])));
        
        writes.add(prefs.setString('theme_id', _safeString(settings['theme'], fallback: 'calm', maxLen: 40)));
        writes.add(prefs.setString('language_code', _safeString(settings['language'], fallback: 'tr', maxLen: 10)));
        writes.add(prefs.setBool('vibration_enabled', _safeBool(settings['vibration'], fallback: true)));
        writes.add(prefs.setBool('sound_enabled', _safeBool(settings['sound'], fallback: true)));
        writes.add(prefs.setBool('confetti_enabled', _safeBool(settings['confetti'], fallback: true)));
        writes.add(prefs.setBool('reminder_enabled', _safeBool(settings['reminder'])));
        writes.add(prefs.setBool('tts_enabled', _safeBool(settings['tts'])));

        await Future.wait(writes);
        
        if (mounted) {
          setState(() {
            _statusMessage = '✅ ${_msg('import_success')} • ${result.files.first.name}';
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _statusMessage = '❌ ${_msg('import_no_file')}';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusMessage = '❌ ${_msg('import_error')}: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  String? _validateImportData(dynamic root) {
    if (root is! Map<String, dynamic>) {
      return DynamicLocalizationHelper.getText({
        'tr': 'Geçersiz dosya biçimi.',
        'en': 'Invalid file format.',
        'ar': 'تنسيق الملف غير صالح.',
        'id': 'Format berkas tidak valid.',
        'ur': 'فائل کی ساخت غلط ہے۔',
        'bn': 'ফাইলের বিন্যাস অবৈধ।',
        'ms': 'Format fail tidak sah.',
        'fa': 'قالب پرونده نامعتبر است.',
        'fr': 'Format de fichier non valide.',
        'zh': '文件格式无效。',
        'ja': 'ファイル形式が無効です。',
        'ru': 'Недопустимый формат файла.',
        'de': 'Ungültiges Dateiformat.',
        'sw': 'Muundo wa faili si sahihi.',
        'ha': 'Tsarin fayil ba daidai ba ne.',
});
    }
    final requiredRoot = ['userId', 'exportDate', 'appVersion', 'data', 'checksum'];
    for (final key in requiredRoot) {
      if (!root.containsKey(key)) {
        return DynamicLocalizationHelper.getText({
          'tr': 'Yedek dosyası eksik alan içeriyor.',
          'en': 'Backup file has missing fields.',
          'ar': 'ملف النسخ الاحتياطي ينقصه حقول.',
          'id': 'Berkas cadangan kekurangan kolom.',
          'ur': 'بیک اپ فائل میں خانے غائب ہیں۔',
          'bn': 'ব্যাকআপ ফাইলে ঘর অনুপস্থিত।',
          'ms': 'Fail sandaran kekurangan medan.',
          'fa': 'پرونده پشتیبان فیلدهای ناقص دارد.',
          'fr': 'Le fichier de sauvegarde a des champs manquants.',
          'zh': '备份文件缺少字段。',
          'ja': 'バックアップファイルに不足している項目があります。',
          'ru': 'В файле резервной копии не хватает полей.',
          'de': 'In der Sicherungsdatei fehlen Felder.',
          'sw': 'Faili la hifadhi rudufu lina sehemu zilizokosekana.',
          'ha': 'Fayil ɗin ajiya yana da filaye da suka ɓace.',
});
      }
    }
    if (root['data'] is! Map<String, dynamic>) {
      return DynamicLocalizationHelper.getText({
        'tr': 'Veri bloğu bozuk.',
        'en': 'Data block is corrupted.',
        'ar': 'كتلة البيانات تالفة.',
        'id': 'Blok data rusak.',
        'ur': 'ڈیٹا بلاک خراب ہے۔',
        'bn': 'ডেটা ব্লক নষ্ট।',
        'ms': 'Blok data rosak.',
        'fa': 'بلوک داده خراب است.',
        'fr': 'Le bloc de données est corrompu.',
        'zh': '数据块已损坏。',
        'ja': 'データブロックが破損しています。',
        'ru': 'Блок данных повреждён.',
        'de': 'Datenblock ist beschädigt.',
        'sw': 'Kizuizi cha data kimeharibika.',
        'ha': 'Tsarin bayanai ya lalace.',
});
    }
    final data = root['data'] as Map<String, dynamic>;
    if (data['zikirCounts'] is! Map<String, dynamic> ||
        data['achievements'] is! Map<String, dynamic> ||
        data['settings'] is! Map<String, dynamic>) {
      return DynamicLocalizationHelper.getText({
        'tr': 'Yedek dosyası şema doğrulamasından geçemedi.',
        'en': 'Backup schema validation failed.',
        'ar': 'فشل التحقق من مخطط النسخة الاحتياطية.',
        'id': 'Validasi skema cadangan gagal.',
        'ur': 'بیک اپ اسکیم کی جانچ ناکام رہی۔',
        'bn': 'ব্যাকআপ স্কিমা যাচাই ব্যর্থ।',
        'ms': 'Pengesahan skema sandaran gagal.',
        'fa': 'اعتبارسنجی طرح پشتیبان ناموفق بود.',
        'fr': 'La validation du schéma de sauvegarde a échoué.',
        'zh': '备份结构校验失败。',
        'ja': 'バックアップのスキーマ検証に失敗しました。',
        'ru': 'Проверка схемы резервной копии не удалась.',
        'de': 'Prüfung des Sicherungsschemas fehlgeschlagen.',
        'sw': 'Uthibitishaji wa muundo wa hifadhi rudufu umeshindikana.',
        'ha': 'Tabbatar da tsarin ajiya ya gaza.',
});
    }
    final payload = {
      'userId': root['userId'],
      'exportDate': root['exportDate'],
      'appVersion': root['appVersion'],
      'data': root['data'],
    };
    final expected = sha256.convert(utf8.encode(jsonEncode(payload))).toString();
    if (root['checksum']?.toString() != expected) {
      return DynamicLocalizationHelper.getText({
        'tr': 'Dosya bütünlüğü doğrulanamadı (checksum).',
        'en': 'File integrity check failed (checksum).',
        'ar': 'فشل التحقق من سلامة الملف (checksum).',
        'id': 'Pemeriksaan integritas berkas gagal (checksum).',
        'ur': 'فائل کی سالمیت کی جانچ ناکام رہی (checksum)۔',
        'bn': 'ফাইলের অখণ্ডতা যাচাই ব্যর্থ (checksum)।',
        'ms': 'Semakan integriti fail gagal (checksum).',
        'fa': 'بررسی یکپارچگی پرونده ناموفق بود (checksum).',
        'fr': 'Le contrôle d\'intégrité du fichier a échoué (checksum).',
        'zh': '文件完整性校验失败（checksum）。',
        'ja': 'ファイルの整合性チェックに失敗しました（checksum）。',
        'ru': 'Проверка целостности файла не удалась (checksum).',
        'de': 'Integritätsprüfung der Datei fehlgeschlagen (checksum).',
        'sw': 'Ukaguzi wa uadilifu wa faili umeshindikana (checksum).',
        'ha': 'Binciken amincin fayil ya gaza (checksum).',
});
    }
    return null;
  }

  int _safeInt(dynamic v, {int max = 2147483647}) {
    final parsed = v is int ? v : int.tryParse(v?.toString() ?? '') ?? 0;
    if (parsed < 0) return 0;
    if (parsed > max) return max;
    return parsed;
  }

  bool _safeBool(dynamic v, {bool fallback = false}) {
    if (v is bool) return v;
    if (v is String) {
      final s = v.toLowerCase();
      if (s == 'true') return true;
      if (s == 'false') return false;
    }
    return fallback;
  }

  String _safeString(dynamic v, {required String fallback, int maxLen = 255}) {
    final s = v?.toString().trim() ?? '';
    if (s.isEmpty) return fallback;
    return s.length > maxLen ? s.substring(0, maxLen) : s;
  }
}

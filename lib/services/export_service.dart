import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'settings_service.dart';
import '../models/zikr_model.dart';
import '../models/goal_model.dart';
import '../utils/localizations.dart';
import '../utils/app_log.dart';

class ExportService {
  final SettingsService _settings;

  ExportService(this._settings);

  Future<void> exportData() async {
    final data = await _prepareData();
    final json = jsonEncode(data);
    
    // Downloads klasörüne kaydet
    try {
      final directory = Directory('/storage/emulated/0/Download');
      if (await directory.exists()) {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final file = File('${directory.path}/zikirmatik_backup_$timestamp.json');
        await file.writeAsString(json);
        
        // Paylaş
        final localizations = AppLocalizations(await _settings.getLanguage());
        await Share.shareXFiles([XFile(file.path)], text: localizations.translate('export_backup_share_text'));
      } else {
        // Fallback: temp directory
        await _saveAndShare(json, 'zikirmatik_backup.json');
      }
    } catch (e) {
      // Fallback: temp directory
      await _saveAndShare(json, 'zikirmatik_backup.json');
    }
  }

  Future<Map<String, dynamic>> _prepareData() async {
    final zikrs = await _settings.getCustomZikrs();
    final currentZikr = await _settings.getSelectedZikr();
    final counter = await _settings.getCurrentCount();
    final totalCounter = await _settings.getTotalCount();
    final today = DateTime.now();
    final dailyCount = await _settings.getDailyCount(today);
    final goals = await _settings.getGoals();
    
    return {
      'export_date': DateTime.now().toIso8601String(),
      'current_zikr': currentZikr,
      'counter': counter,
      'total_counter': totalCounter,
      'daily_count': dailyCount,
      'zikrs': zikrs.map((z) => z.toJson()).toList(),
      'goals': goals.map((g) => g.toJson()).toList(),
    };
  }

  String _convertToCSV(Map<String, dynamic> data) {
    // Removed - CSV not needed
    return '';
  }

  Future<void> _saveAndShare(String content, String filename) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsString(content);
    final localizations = AppLocalizations(await _settings.getLanguage());
    await Share.shareXFiles([XFile(file.path)], text: localizations.translate('export_share_text'));
  }

  Future<Map<String, dynamic>?> importFromFile() async {
    try {
      // Android Downloads klasörüne direkt git
      final localizations = AppLocalizations(await _settings.getLanguage());
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowedExtensions: null,
        dialogTitle: localizations.translate('export_select_backup'),
      );

      if (result == null || result.files.isEmpty) return null;

      final file = File(result.files.single.path!);
      
      // Sadece .json dosyalarını kabul et
      if (!file.path.endsWith('.json')) {
        throw Exception('Please select a JSON file');
      }
      
      final content = await file.readAsString();
      return _importFromJSON(content);
    } catch (e) {
      appLog('Import error: $e');
    }
    return null;
  }

  Map<String, dynamic>? _importFromJSON(String content) {
    try {
      final data = jsonDecode(content) as Map<String, dynamic>;
      return {
        'counter': data['counter'] ?? 0,
        'total_counter': data['total_counter'] ?? 0,
        'zikrs': (data['zikrs'] as List?)?.map((z) => ZikrModel.fromJson(z)).toList() ?? [],
        'goals': (data['goals'] as List?)?.map((g) => Goal.fromJson(g)).toList() ?? [],
      };
    } catch (e) {
      appLog('JSON import error: $e');
      return null;
    }
  }

  Map<String, dynamic>? _importFromCSV(String content) {
    // Removed - CSV not needed
    return null;
  }
}

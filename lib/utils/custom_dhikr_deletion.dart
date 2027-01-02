import '../models/zikr_model.dart';
import '../services/counter_logic.dart';
import '../services/settings_service.dart';

/// Persists a custom-dhikr delete so a removed active dhikr cannot leave its
/// session count or selected id on disk.
class CustomDhikrDeletion {
  static Future<void> persist({
    required List<ZikrModel> remainingCustom,
    required bool deletedWasSelected,
    required String fallbackId,
    SettingsService? settings,
    CounterLogic? counter,
  }) async {
    final settingsService = settings ?? SettingsService();
    await settingsService.saveCustomZikrs(remainingCustom);
    if (!deletedWasSelected) return;

    await settingsService.saveSelectedZikr(fallbackId);
    await (counter ?? CounterLogic()).resetCounter();
  }
}

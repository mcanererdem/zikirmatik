import 'dart:async';

import '../models/goal_model.dart';
import '../services/settings_service.dart';
import '../services/widget_service.dart';

class CounterLogic {
  final SettingsService _settingsService = SettingsService();

  /// Serializes persistence so overlapping taps cannot lose increments.
  static Future<void> _writeChain = Future<void>.value();

  static Future<T> enqueueWrite<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _writeChain = _writeChain.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }
  
  Future<void> incrementCounter(int currentCount, String? selectedZikrId) {
    return enqueueWrite(() async {
      final List<Future<dynamic>> futures = [
        _settingsService.saveCurrentCount(currentCount),
        _settingsService.updateStreak(),
        WidgetService.updateWidget(currentCount),
      ];

      final today = DateTime.now();
      final todayCount = await _settingsService.getDailyCount(today);

      futures.add(_settingsService.saveDailyCount(today, todayCount + 1));
      futures.add(_settingsService.incrementHourlyCount(today));
      futures.add(_settingsService.incrementWeeklyCount());
      futures.add(_settingsService.incrementMonthlyCount());
      futures.add(_settingsService.incrementTotalCount(1));

      if (selectedZikrId != null) {
        for (var type in ['daily', 'weekly', 'monthly']) {
          final period = _settingsService.getPeriodKey(type);
          futures.add(_settingsService.incrementZikrCount(selectedZikrId, period));
        }
      }

      await Future.wait(futures);
    });
  }

  Future<Map<String, dynamic>> updateGoalProgress(List<Goal> goals, String? selectedZikrId) {
    return enqueueWrite(() async {
      // Disk is authoritative: overlapping taps can pass a stale in-memory list.
      final storedGoals = await _settingsService.getGoals();
      final latestGoals = storedGoals.isNotEmpty ? storedGoals : goals;
      final applicableGoals = latestGoals
          .where((g) => !g.isCompleted && !g.isExpired() && g.zikrId == selectedZikrId)
          .toList();
      final newProgressById = <String, int>{};
      final completedGoals = <Goal>[];

      for (var goal in applicableGoals) {
        final newProgress = goal.currentProgress + 1;
        newProgressById[goal.id] = newProgress;
        if (newProgress >= goal.targetCount) {
          completedGoals.add(goal);
        }
      }

      await Future.wait(applicableGoals.map(
        (goal) => _settingsService.updateGoalProgress(goal.id, newProgressById[goal.id]!),
      ));

      // Sadece ilk tamamlanan goal için bildirim göster
      if (completedGoals.isNotEmpty) {
        final firstCompleted = completedGoals.first;
        final streakInfo = await _settingsService.completeGoal(firstCompleted.id);

        // Diğer tamamlanan goal'ları sessizce tamamla
        if (completedGoals.length > 1) {
          await Future.wait(completedGoals
              .skip(1)
              .map((goal) => _settingsService.completeGoal(goal.id)));
        }

        return {
          'goals': await _settingsService.getGoals(),
          'streakInfo': streakInfo,
          'goalType': firstCompleted.type,
        };
      }

      return {'goals': await _settingsService.getGoals()};
    });
  }

  Future<void> resetCounter() {
    return enqueueWrite(() async {
      await _settingsService.saveCurrentCount(0);
      await WidgetService.updateWidgetImmediate();
    });
  }
}

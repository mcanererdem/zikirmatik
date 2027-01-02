import 'dart:async';

import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/goal_model.dart';
import '../services/settings_service.dart';
import '../services/widget_service.dart';
import '../utils/widget_count_sync.dart';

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

  Future<void> incrementCounter(
    int currentCount,
    String? selectedZikrId, {
    String? userId,
  }) {
    return enqueueWrite(() async {
      await _persistIncrement(
        currentCount: currentCount,
        selectedZikrId: selectedZikrId,
        userId: userId,
        amount: 1,
        refreshWidget: true,
      );
    });
  }

  /// Applies pending home-widget taps to the same totals as in-app taps.
  ///
  /// Reads and clears widget events on the write queue so a second sync cannot
  /// apply the same taps. A loop picks up taps that land while a sync is writing.
  Future<int> applyPendingWidgetEvents({
    String? userId,
    String? selectedZikrId,
  }) {
    return enqueueWrite(() async {
      for (var i = 0; i < 8; i++) {
        final appCount = await _settingsService.getCurrentCount();
        final pendingDelta = await HomeWidget.getWidgetData<int>(
              'widget_pending_delta',
              defaultValue: 0,
            ) ??
            0;
        final pendingReset = await HomeWidget.getWidgetData<bool>(
              'widget_pending_reset',
              defaultValue: false,
            ) ??
            false;
        final widgetCount = await HomeWidget.getWidgetData<int>(
              'counter',
              defaultValue: appCount,
            ) ??
            appCount;

        final delta = WidgetCountSync.fallbackDelta(
          appCount: appCount,
          widgetCount: widgetCount,
          pendingDelta: pendingDelta,
          pendingReset: pendingReset,
        );

        if (delta <= 0 && !pendingReset) break;

        if (delta > 0) {
          await _persistIncrement(
            currentCount: appCount + delta,
            selectedZikrId: selectedZikrId,
            userId: userId,
            amount: delta,
            refreshWidget: false,
          );
          await _updateGoalProgressUnlocked(
            await _settingsService.getGoals(),
            amount: delta,
          );
        }
        if (pendingReset) {
          await _settingsService.saveCurrentCount(
            WidgetCountSync.sessionCountAfterEvents(
              appCount: appCount,
              widgetCount: widgetCount,
              pendingDelta: pendingDelta,
              pendingReset: true,
            ),
          );
        }

        final latestPending = await HomeWidget.getWidgetData<int>(
              'widget_pending_delta',
              defaultValue: 0,
            ) ??
            0;
        final consumed = WidgetCountSync.pendingIncrements(pendingDelta);
        final remaining = latestPending - consumed;
        await HomeWidget.saveWidgetData<int>(
          'widget_pending_delta',
          remaining < 0 ? 0 : remaining,
        );
        if (pendingReset) {
          final stillReset = await HomeWidget.getWidgetData<bool>(
                'widget_pending_reset',
                defaultValue: false,
              ) ??
              false;
          // Clear only the reset we just applied. A later widget reset stays pending.
          if (stillReset) {
            await HomeWidget.saveWidgetData<bool>('widget_pending_reset', false);
          }
        }

        await HomeWidget.saveWidgetData<int>(
          'counter',
          await _settingsService.getCurrentCount(),
        );
      }

      await WidgetService.updateWidgetImmediate();
      return _settingsService.getCurrentCount();
    });
  }

  Future<void> _persistIncrement({
    required int currentCount,
    required String? selectedZikrId,
    required String? userId,
    required int amount,
    required bool refreshWidget,
  }) async {
    if (amount <= 0) return;

    final today = DateTime.now();
    final todayCount = await _settingsService.getDailyCount(today);

    final futures = <Future<dynamic>>[
      _settingsService.saveCurrentCount(currentCount),
      _settingsService.updateStreak(),
      _settingsService.saveDailyCount(today, todayCount + amount),
      _settingsService.incrementHourlyCount(today, amount),
      _settingsService.incrementWeeklyCount(amount),
      _settingsService.incrementMonthlyCount(amount),
      _settingsService.incrementTotalCount(amount),
    ];

    if (selectedZikrId != null) {
      for (var type in ['daily', 'weekly', 'monthly']) {
        final period = _settingsService.getPeriodKey(type);
        futures.add(
          _settingsService.incrementZikrCount(selectedZikrId, period, amount),
        );
      }
    }

    if (userId != null && userId.isNotEmpty) {
      futures.add(_incrementTotalZikrs(userId, amount));
    }

    await Future.wait(futures);
    if (refreshWidget) {
      await WidgetService.updateWidget(currentCount);
    }
  }

  Future<void> _incrementTotalZikrs(String userId, int amount) async {
    final prefs = await SharedPreferences.getInstance();
    final currentTotal = prefs.getInt('total_zikrs_$userId') ?? 0;
    await prefs.setInt('total_zikrs_$userId', currentTotal + amount);
    await prefs.setString(
      'last_zikr_date_$userId',
      DateTime.now().toIso8601String(),
    );
  }

  Future<Map<String, dynamic>> updateGoalProgress(
    List<Goal> goals,
    String? selectedZikrId,
  ) {
    // Home and widget taps still pass the selected dhikr. Goal progress counts
    // every dhikr, so this argument is unused here.
    return enqueueWrite(
      () => _updateGoalProgressUnlocked(goals, amount: 1),
    );
  }

  Future<Map<String, dynamic>> _updateGoalProgressUnlocked(
    List<Goal> goals, {
    required int amount,
  }) async {
    // Disk is authoritative: overlapping taps can pass a stale in-memory list.
    final storedGoals = await _settingsService.getGoals();
    final latestGoals = storedGoals.isNotEmpty ? storedGoals : goals;
    // Daily, weekly, and monthly goals count every dhikr tap. Binding progress
    // to one zikr id left the written goal sitting still while the user counted.
    final completedGoals = <Goal>[];
    final updatedGoals = <Goal>[];
    final now = DateTime.now();

    for (final goal in latestGoals) {
      if (goal.isCompleted || goal.isExpired()) {
        updatedGoals.add(goal);
        continue;
      }
      final newProgress = goal.currentProgress + amount;
      final reached = newProgress >= goal.targetCount;
      final updated = goal.copyWith(
        currentProgress: newProgress,
        isCompleted: reached ? true : goal.isCompleted,
        completedDate: reached ? now : goal.completedDate,
      );
      updatedGoals.add(updated);
      if (reached) {
        completedGoals.add(updated);
      }
    }

    // One write per tap. Concurrent per-goal saves used to overwrite sibling
    // progress when a daily goal and a weekly goal were both active.
    await _settingsService.saveGoals(updatedGoals);

    // Sadece ilk tamamlanan goal için bildirim göster
    if (completedGoals.isNotEmpty) {
      final firstCompleted = completedGoals.first;
      final streakInfo =
          await _settingsService.recordGoalCompletion(firstCompleted.type);

      if (completedGoals.length > 1) {
        for (final goal in completedGoals.skip(1)) {
          await _settingsService.recordGoalCompletion(goal.type);
        }
      }

      return {
        'goals': await _settingsService.getGoals(),
        'streakInfo': streakInfo,
        'goalType': firstCompleted.type,
      };
    }

    return {'goals': await _settingsService.getGoals()};
  }

  Future<void> resetCounter() {
    return enqueueWrite(() async {
      await _settingsService.saveCurrentCount(0);
      await WidgetService.updateWidgetImmediate();
    });
  }
}

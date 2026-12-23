import '../models/family_onboarding_result.dart';

import 'package:homeschool_hub/models/header_models.dart';

class HubSnapshot {
  final List<ChildProfile> children;
  final List<LessonModule> modules;
  final List<ScheduleSlot> scheduleSlots;
  final List<Shortcut> shortcuts;

  const HubSnapshot({
    this.children = const [],
    this.modules = const [],
    this.scheduleSlots = const [],
    this.shortcuts = const [],
  });

  /// Returns all modules scheduled for [childId] on [date], ordered by slotOrder.
  List<LessonModule> modulesForChildOnDate(String childId, DateTime date) {
    final matchingSlots =
        scheduleSlots
            .where(
              (s) => s.childId == childId && _isSameDay(s.scheduledDate, date),
            )
            .toList()
          ..sort((a, b) => a.slotOrder.compareTo(b.slotOrder));

    final moduleById = {for (final m in modules) m.id: m};
    return [
      for (final slot in matchingSlots)
        if (moduleById.containsKey(slot.moduleId)) moduleById[slot.moduleId]!,
    ];
  }

  /// Returns modules for [childId] that currently have no ScheduleSlot assigned.
  List<LessonModule> unscheduledModulesForChild(String childId) {
    final scheduledModuleIds = scheduleSlots
        .where((s) => s.childId == childId)
        .map((s) => s.moduleId)
        .toSet();

    return modules
        .where(
          (m) => m.childId == childId && !scheduledModuleIds.contains(m.id),
        )
        .toList();
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

abstract class HubRepository {
  /// Reactive stream of the family's current children, modules, slots, and shortcuts.
  Stream<HubSnapshot> watchHubSnapshot();

  /// Fetches the current snapshot once.
  Future<HubSnapshot> getHubSnapshot();

  /// Applies new family setup data (children, shortcuts, and optional Week 1 starter items).
  Future<void> applyOnboarding(FamilyOnboardingResult result);

  /// Creates or updates a reusable LessonModule.
  Future<void> upsertModule(LessonModule module);

  /// Deletes a LessonModule and any associated ScheduleSlots.
  Future<void> deleteModule(String moduleId);

  /// Updates completion/progress status for a LessonModule.
  Future<void> updateModuleStatus(String moduleId, LessonStatus status);

  /// Assigns [moduleId] to [targetDate] (or unschedules it when [targetDate] is null).
  Future<void> rescheduleModule({
    required String childId,
    required String moduleId,
    required DateTime? targetDate,
  });

  /// Shifts all incomplete scheduled modules for [childId] on or after [fromDate] forward by +1 day.
  Future<void> pushUnfinishedForward({
    required String childId,
    required DateTime fromDate,
  });

  /// Adds or updates a launchable Shortcut.
  Future<void> upsertShortcut(Shortcut shortcut);

  /// Deletes a Shortcut by ID.
  Future<void> deleteShortcut(String shortcutId);

  void dispose();
}

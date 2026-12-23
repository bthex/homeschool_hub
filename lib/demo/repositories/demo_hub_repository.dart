import 'dart:async';

import '../../models/family_onboarding_result.dart';
import '../../repositories/hub_repository.dart';

import 'package:homeschool_hub/models/header_models.dart';

class DemoHubRepository implements HubRepository {
  final _controller = StreamController<HubSnapshot>.broadcast();

  late final DateTime _today = _normalizeDate(DateTime.now());

  late List<ChildProfile> _children;
  late List<Shortcut> _shortcuts;
  late List<LessonModule> _modules;
  late List<ScheduleSlot> _slots;

  DemoHubRepository() {
    _seedDefaultData();
  }

  static DateTime _normalizeDate(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _seedDefaultData() {
    _children = const [
      ChildProfile(id: 'c1', name: 'Leo', age: 9, readingLevel: 'Independent'),
      ChildProfile(
        id: 'c2',
        name: 'Maya',
        age: 7,
        readingLevel: 'Early Reader',
      ),
    ];

    _shortcuts = const [
      Shortcut(
        id: 's_typing',
        title: 'TypingClub',
        url: 'https://www.typingclub.com',
        subject: 'Keyboarding',
        note: 'Complete 15 mins of typing practice',
      ),
      Shortcut(
        id: 's_epic',
        title: 'Epic Reading',
        url: 'https://www.getepic.com',
        subject: 'Reading',
        note: 'Read-to-Me or independent shelf pick',
      ),
    ];

    _modules = const [
      LessonModule(
        id: 'm1',
        childId: 'c1',
        subject: 'Keyboarding',
        topic: 'Home Row Mastery',
        title: 'TypingClub Lesson 4',
        estimatedMinutes: 15,
        status: LessonStatus.scheduled,
        shortcutId: 's_typing',
      ),
      LessonModule(
        id: 'm2',
        childId: 'c1',
        subject: 'Math',
        topic: 'Fractions Unit',
        title: 'Equivalent Fractions Practice',
        estimatedMinutes: 25,
        status: LessonStatus.scheduled,
      ),
      LessonModule(
        id: 'm3',
        childId: 'c1',
        subject: 'Science',
        topic: 'Space & Planets',
        title: 'Inner vs. Outer Planets Exploration',
        estimatedMinutes: 20,
        status: LessonStatus.scheduled,
      ),
      LessonModule(
        id: 'm4',
        childId: 'c1',
        subject: 'Writing',
        topic: 'Nature Journal',
        title: 'Field Observation Paragraph',
        estimatedMinutes: 20,
        status: LessonStatus.unscheduled,
      ),
      LessonModule(
        id: 'm5',
        childId: 'c2',
        subject: 'Reading',
        topic: 'Ancient Civilizations',
        title: 'Storybook + Vocabulary Check',
        estimatedMinutes: 20,
        status: LessonStatus.scheduled,
        shortcutId: 's_epic',
      ),
    ];

    _slots = [
      ScheduleSlot(
        id: 'slot_1',
        childId: 'c1',
        moduleId: 'm1',
        scheduledDate: _today,
        slotOrder: 0,
      ),
      ScheduleSlot(
        id: 'slot_2',
        childId: 'c1',
        moduleId: 'm2',
        scheduledDate: _today,
        slotOrder: 1,
      ),
      ScheduleSlot(
        id: 'slot_3',
        childId: 'c1',
        moduleId: 'm3',
        scheduledDate: _today.add(const Duration(days: 1)),
        slotOrder: 0,
      ),
      ScheduleSlot(
        id: 'slot_4',
        childId: 'c2',
        moduleId: 'm5',
        scheduledDate: _today,
        slotOrder: 0,
      ),
    ];
  }

  HubSnapshot _currentSnapshot() => HubSnapshot(
    children: List.unmodifiable(_children),
    modules: List.unmodifiable(_modules),
    scheduleSlots: List.unmodifiable(_slots),
    shortcuts: List.unmodifiable(_shortcuts),
  );

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(_currentSnapshot());
    }
  }

  @override
  Stream<HubSnapshot> watchHubSnapshot() async* {
    yield _currentSnapshot();
    yield* _controller.stream;
  }

  @override
  Future<HubSnapshot> getHubSnapshot() async => _currentSnapshot();

  @override
  Future<void> applyOnboarding(FamilyOnboardingResult result) async {
    final newChildren = <ChildProfile>[];
    for (var i = 0; i < result.children.length; i++) {
      final c = result.children[i];
      newChildren.add(
        ChildProfile(
          id: 'child_${i + 1}',
          name: c.name,
          readingLevel: c.readingLevel.isEmpty ? null : c.readingLevel,
          independenceLevel: c.independenceLevel,
          preferredFormats: c.preferredFormats,
        ),
      );
    }

    _children = newChildren.isNotEmpty
        ? newChildren
        : const [ChildProfile(id: 'c1', name: 'Student 1')];

    _shortcuts = [
      for (var i = 0; i < result.shortcuts.length; i++)
        Shortcut(
          id: 'sc_${i + 1}',
          title: result.shortcuts[i].title,
          url: result.shortcuts[i].url,
          subject: result.shortcuts[i].subject,
          note:
              'Open ${result.shortcuts[i].title} (${result.shortcuts[i].subject})',
        ),
    ];

    final newModules = <LessonModule>[];
    final newSlots = <ScheduleSlot>[];

    if (result.seedWeekOneStarter) {
      final firstShortcut = _shortcuts.isNotEmpty ? _shortcuts.first.id : null;
      for (final child in _children) {
        final mA = LessonModule(
          id: 'wk1_a_${child.id}',
          childId: child.id,
          subject: 'Reading & Audio',
          topic: 'Week 1 Starter',
          title: '20-Min Discovery Shelf or Read-to-Me',
          estimatedMinutes: 20,
          status: LessonStatus.scheduled,
          shortcutId: firstShortcut,
        );
        final mB = LessonModule(
          id: 'wk1_b_${child.id}',
          childId: child.id,
          subject: 'Core Practice',
          topic: 'Week 1 Starter',
          title: 'Focused Skill Check-In',
          estimatedMinutes: 20,
          status: LessonStatus.scheduled,
        );
        final mC = LessonModule(
          id: 'wk1_c_${child.id}',
          childId: child.id,
          subject: 'Project / Exploration',
          topic: 'Week 1 Starter',
          title: 'Backlog Mini-Project',
          estimatedMinutes: 25,
          status: LessonStatus.unscheduled,
        );

        newModules.addAll([mA, mB, mC]);
        newSlots.addAll([
          ScheduleSlot(
            id: 'slot_${mA.id}',
            childId: child.id,
            moduleId: mA.id,
            scheduledDate: _today,
            slotOrder: 0,
          ),
          ScheduleSlot(
            id: 'slot_${mB.id}',
            childId: child.id,
            moduleId: mB.id,
            scheduledDate: _today.add(const Duration(days: 1)),
            slotOrder: 0,
          ),
        ]);
      }
    }

    _modules = newModules;
    _slots = newSlots;
    _emit();
  }

  @override
  Future<void> upsertModule(LessonModule module) async {
    final idx = _modules.indexWhere((m) => m.id == module.id);
    if (idx >= 0) {
      _modules[idx] = module;
    } else {
      _modules.add(module);
    }
    _emit();
  }

  @override
  Future<void> deleteModule(String moduleId) async {
    _modules.removeWhere((m) => m.id == moduleId);
    _slots.removeWhere((s) => s.moduleId == moduleId);
    _emit();
  }

  @override
  Future<void> updateModuleStatus(String moduleId, LessonStatus status) async {
    final idx = _modules.indexWhere((m) => m.id == moduleId);
    if (idx >= 0) {
      _modules[idx] = _modules[idx].copyWith(status: status);
      _emit();
    }
  }

  @override
  Future<void> rescheduleModule({
    required String childId,
    required String moduleId,
    required DateTime? targetDate,
  }) async {
    _slots.removeWhere((s) => s.moduleId == moduleId);

    if (targetDate == null) {
      await updateModuleStatus(moduleId, LessonStatus.unscheduled);
      return;
    }

    final normalized = _normalizeDate(targetDate);
    final existingCount = _slots
        .where(
          (s) => s.childId == childId && _sameDay(s.scheduledDate, normalized),
        )
        .length;

    _slots.add(
      ScheduleSlot(
        id: 'slot_${moduleId}_${normalized.millisecondsSinceEpoch}',
        childId: childId,
        moduleId: moduleId,
        scheduledDate: normalized,
        slotOrder: existingCount,
      ),
    );

    final idx = _modules.indexWhere((m) => m.id == moduleId);
    if (idx >= 0 && !_modules[idx].isCompleted) {
      _modules[idx] = _modules[idx].copyWith(status: LessonStatus.scheduled);
    }
    _emit();
  }

  @override
  Future<void> pushUnfinishedForward({
    required String childId,
    required DateTime fromDate,
  }) async {
    final normalizedFrom = _normalizeDate(fromDate);
    final completedIds = _modules
        .where((m) => m.childId == childId && m.isCompleted)
        .map((m) => m.id)
        .toSet();

    _slots = [
      for (final slot in _slots)
        if (slot.childId == childId &&
            !completedIds.contains(slot.moduleId) &&
            !slot.scheduledDate.isBefore(normalizedFrom))
          slot.copyWith(
            scheduledDate: slot.scheduledDate.add(const Duration(days: 1)),
          )
        else
          slot,
    ];

    for (var i = 0; i < _modules.length; i++) {
      final m = _modules[i];
      if (m.childId == childId &&
          !m.isCompleted &&
          m.status == LessonStatus.scheduled) {
        _modules[i] = m.copyWith(status: LessonStatus.carriedOver);
      }
    }
    _emit();
  }

  @override
  Future<void> upsertShortcut(Shortcut shortcut) async {
    final idx = _shortcuts.indexWhere((s) => s.id == shortcut.id);
    if (idx >= 0) {
      _shortcuts[idx] = shortcut;
    } else {
      _shortcuts.add(shortcut);
    }
    _emit();
  }

  @override
  Future<void> deleteShortcut(String shortcutId) async {
    _shortcuts.removeWhere((s) => s.id == shortcutId);
    _emit();
  }

  @override
  void dispose() {
    _controller.close();
  }
}

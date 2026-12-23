import '../../models/family_onboarding_result.dart';
import '../models/demo_child.dart';
import '../models/demo_module.dart';
import '../models/demo_shortcut.dart';

class DemoHubFixtures {
  static DateTime normalizedToday([DateTime? now]) {
    final current = now ?? DateTime.now();
    return DateTime(current.year, current.month, current.day);
  }

  static const List<DemoChild> defaultChildren = [
    DemoChild('c1', 'Leo'),
    DemoChild('c2', 'Maya'),
  ];

  static const List<DemoShortcut> defaultShortcuts = [
    DemoShortcut(
      id: 's_typing',
      title: 'TypingClub',
      url: 'https://www.typingclub.com',
      subject: 'Keyboarding',
      note: 'Complete 15 mins of typing practice',
    ),
    DemoShortcut(
      id: 's_epic',
      title: 'Epic Reading',
      url: 'https://www.getepic.com',
      subject: 'Reading',
      note: 'Read-to-Me or independent shelf pick',
    ),
  ];

  static List<DemoModule> defaultModules(DateTime today) {
    return [
      DemoModule(
        id: 'm1',
        childId: 'c1',
        subject: 'Keyboarding',
        topic: 'Home Row Mastery',
        title: 'TypingClub Lesson 4',
        minutes: 15,
        shortcutId: 's_typing',
        scheduledDate: today,
      ),
      DemoModule(
        id: 'm2',
        childId: 'c1',
        subject: 'Math',
        topic: 'Fractions Unit',
        title: 'Equivalent Fractions Practice',
        minutes: 25,
        scheduledDate: today,
      ),
      DemoModule(
        id: 'm3',
        childId: 'c1',
        subject: 'Science',
        topic: 'Space & Planets',
        title: 'Inner vs. Outer Planets Exploration',
        minutes: 20,
        scheduledDate: today.add(const Duration(days: 1)),
      ),
      DemoModule(
        id: 'm4',
        childId: 'c1',
        subject: 'Writing',
        topic: 'Nature Journal',
        title: 'Field Observation Paragraph',
        minutes: 20,
        scheduledDate: null,
      ),
      DemoModule(
        id: 'm5',
        childId: 'c2',
        subject: 'Reading',
        topic: 'Ancient Civilizations',
        title: 'Storybook + Vocabulary Check',
        minutes: 20,
        shortcutId: 's_epic',
        scheduledDate: today,
      ),
    ];
  }

  static ({
    List<DemoChild> children,
    List<DemoShortcut> shortcuts,
    List<DemoModule> modules,
  })
  buildFromOnboarding(
    FamilyOnboardingResult result, {
    required DateTime today,
  }) {
    final mappedChildren = <DemoChild>[];
    for (var i = 0; i < result.children.length; i++) {
      final c = result.children[i];
      mappedChildren.add(DemoChild('child_${i + 1}', c.name));
    }

    final activeChildren = mappedChildren.isNotEmpty
        ? mappedChildren
        : const [DemoChild('c1', 'Student 1')];

    final mappedShortcuts = <DemoShortcut>[];
    for (var i = 0; i < result.shortcuts.length; i++) {
      final s = result.shortcuts[i];
      mappedShortcuts.add(
        DemoShortcut(
          id: 'sc_${i + 1}',
          title: s.title,
          url: s.url,
          subject: s.subject,
          note: 'Open ${s.title} (${s.subject})',
          openExternal: s.openExternal,
        ),
      );
    }

    final starterModules = <DemoModule>[];
    if (result.seedWeekOneStarter) {
      for (final child in activeChildren) {
        final firstShortcut = mappedShortcuts.isNotEmpty
            ? mappedShortcuts.first.id
            : null;
        starterModules.addAll([
          DemoModule(
            id: 'wk1_a_${child.id}',
            childId: child.id,
            subject: 'Reading & Audio',
            topic: 'Week 1 Starter',
            title: '20-Min Discovery Shelf or Read-to-Me',
            minutes: 20,
            shortcutId: firstShortcut,
            scheduledDate: today,
          ),
          DemoModule(
            id: 'wk1_b_${child.id}',
            childId: child.id,
            subject: 'Core Practice',
            topic: 'Week 1 Starter',
            title: 'Focused Skill Check-In',
            minutes: 20,
            scheduledDate: today.add(const Duration(days: 1)),
          ),
          DemoModule(
            id: 'wk1_c_${child.id}',
            childId: child.id,
            subject: 'Project / Exploration',
            topic: 'Week 1 Starter',
            title: 'Backlog Mini-Project',
            minutes: 25,
            scheduledDate: null,
          ),
        ]);
      }
    }

    return (
      children: activeChildren,
      shortcuts: mappedShortcuts,
      modules: starterModules,
    );
  }
}

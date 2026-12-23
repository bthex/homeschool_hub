import 'onboarding_child_draft.dart';
import 'onboarding_shortcut_draft.dart';

class FamilyOnboardingResult {
  final String familyName;
  final String weeklyPrepDay;
  final bool seedWeekOneStarter;
  final List<OnboardingChildDraft> children;
  final List<OnboardingShortcutDraft> shortcuts;

  const FamilyOnboardingResult({
    required this.familyName,
    required this.weeklyPrepDay,
    required this.seedWeekOneStarter,
    required this.children,
    required this.shortcuts,
  });
}

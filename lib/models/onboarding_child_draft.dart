class OnboardingChildDraft {
  final String name;
  final String ageOrGrade;
  final String readingLevel;
  final String independenceLevel;
  final List<String> preferredFormats;

  const OnboardingChildDraft({
    required this.name,
    this.ageOrGrade = '',
    this.readingLevel = '',
    this.independenceLevel = 'Guided',
    this.preferredFormats = const ['Read-to-Me / Audio', 'Interactive / Quiz'],
  });
}

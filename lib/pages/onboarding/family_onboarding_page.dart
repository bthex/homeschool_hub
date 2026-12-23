import 'package:flutter/material.dart';

import '../../models/family_onboarding_result.dart';
import '../../models/onboarding_child_draft.dart';
import '../../models/onboarding_shortcut_draft.dart';

class FamilyOnboardingPage extends StatefulWidget {
  final String initialParentIdentifier;
  final void Function(FamilyOnboardingResult result) onComplete;
  final VoidCallback? onCancel;

  const FamilyOnboardingPage({
    super.key,
    this.initialParentIdentifier = '',
    required this.onComplete,
    this.onCancel,
  });

  @override
  State<FamilyOnboardingPage> createState() => _FamilyOnboardingPageState();
}

class _FamilyOnboardingPageState extends State<FamilyOnboardingPage> {
  int _currentStep = 0;

  final _familyNameController = TextEditingController(text: 'Our Homeschool');
  String _weeklyPrepDay = 'Sunday';
  bool _seedWeekOneStarter = true;

  final _childNameController = TextEditingController();
  final _childAgeController = TextEditingController();
  final _childReadingController = TextEditingController();
  String _childIndependence = 'Guided';
  final Set<String> _selectedFormats = {
    'Read-to-Me / Audio',
    'Interactive / Quiz',
  };

  final List<String> _allFormats = const [
    'Read-to-Me / Audio',
    'Video',
    'Interactive / Quiz',
    'Hands-On',
  ];

  final List<OnboardingChildDraft> _children = [
    const OnboardingChildDraft(
      name: 'Leo',
      ageOrGrade: 'Age 9 • Grade 4',
      readingLevel: 'Independent',
      independenceLevel: 'Guided',
      preferredFormats: ['Interactive / Quiz', 'Hands-On'],
    ),
  ];

  final _shortcutTitleController = TextEditingController();
  final _shortcutUrlController = TextEditingController();
  final _shortcutSubjectController = TextEditingController(text: 'General');
  bool _shortcutOpenExternal = false;

  final List<OnboardingShortcutDraft> _shortcuts = [
    const OnboardingShortcutDraft(
      title: 'TypingClub',
      url: 'https://www.typingclub.com',
      subject: 'Keyboarding',
    ),
    const OnboardingShortcutDraft(
      title: 'Epic Reading',
      url: 'https://www.getepic.com',
      subject: 'Reading',
    ),
  ];

  @override
  void dispose() {
    _familyNameController.dispose();
    _childNameController.dispose();
    _childAgeController.dispose();
    _childReadingController.dispose();
    _shortcutTitleController.dispose();
    _shortcutUrlController.dispose();
    _shortcutSubjectController.dispose();
    super.dispose();
  }

  void _addChild() {
    final name = _childNameController.text.trim();
    if (name.isEmpty) return;

    setState(() {
      _children.add(
        OnboardingChildDraft(
          name: name,
          ageOrGrade: _childAgeController.text.trim(),
          readingLevel: _childReadingController.text.trim(),
          independenceLevel: _childIndependence,
          preferredFormats: _selectedFormats.toList(),
        ),
      );
      _childNameController.clear();
      _childAgeController.clear();
      _childReadingController.clear();
      _childIndependence = 'Guided';
    });
  }

  void _addShortcut() {
    final rawTitle = _shortcutTitleController.text.trim();
    final rawUrl = _shortcutUrlController.text.trim();
    if (rawTitle.isEmpty || rawUrl.isEmpty) return;

    final normalizedUrl =
        RegExp(r'^https?://', caseSensitive: false).hasMatch(rawUrl)
        ? rawUrl
        : 'https://$rawUrl';

    setState(() {
      _shortcuts.add(
        OnboardingShortcutDraft(
          title: rawTitle,
          url: normalizedUrl,
          subject: _shortcutSubjectController.text.trim().isEmpty
              ? 'General'
              : _shortcutSubjectController.text.trim(),
          //openExternal: _shortcutOpenExternal,
        ),
      );
      _shortcutTitleController.clear();
      _shortcutUrlController.clear();
      _shortcutOpenExternal = false;
    });
  }

  void _finishOnboarding() {
    final activeChildren = List<OnboardingChildDraft>.from(_children);
    if (activeChildren.isEmpty) {
      activeChildren.add(const OnboardingChildDraft(name: 'Student 1'));
    }

    widget.onComplete(
      FamilyOnboardingResult(
        familyName: _familyNameController.text.trim().isEmpty
            ? 'Our Homeschool'
            : _familyNameController.text.trim(),
        weeklyPrepDay: _weeklyPrepDay,
        seedWeekOneStarter: _seedWeekOneStarter,
        children: activeChildren,
        shortcuts: List<OnboardingShortcutDraft>.from(_shortcuts),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Setup & Onboarding'),
        leading: widget.onCancel != null
            ? IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Exit Setup',
                onPressed: widget.onCancel,
              )
            : null,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Stepper(
            currentStep: _currentStep,
            onStepTapped: (step) => setState(() => _currentStep = step),
            onStepContinue: () {
              if (_currentStep < 2) {
                setState(() => _currentStep += 1);
              } else {
                _finishOnboarding();
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep -= 1);
              } else {
                widget.onCancel?.call();
              }
            },
            controlsBuilder: (context, details) {
              final isLast = _currentStep == 2;
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(
                  children: [
                    FilledButton(
                      onPressed: details.onStepContinue,
                      child: Text(isLast ? 'Finish & Open Hub' : 'Continue'),
                    ),
                    const SizedBox(width: 12),
                    if (_currentStep > 0 || widget.onCancel != null)
                      OutlinedButton(
                        onPressed: details.onStepCancel,
                        child: Text(_currentStep > 0 ? 'Back' : 'Cancel'),
                      ),
                  ],
                ),
              );
            },
            steps: [
              Step(
                title: const Text('Family & Rhythm'),
                isActive: _currentStep >= 0,
                state: _currentStep > 0
                    ? StepState.complete
                    : StepState.indexed,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.initialParentIdentifier.isNotEmpty) ...[
                      Text(
                        'Signed in as ${widget.initialParentIdentifier}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _familyNameController,
                      decoration: const InputDecoration(
                        labelText: 'Family or Hub Name',
                        hintText: 'e.g., Miller Family Hub',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _weeklyPrepDay,
                      decoration: const InputDecoration(
                        labelText: 'Weekly Prep & Reschedule Check-In Day',
                        border: OutlineInputBorder(),
                      ),
                      items: const ['Sunday', 'Friday', 'Saturday', 'Monday']
                          .map(
                            (d) => DropdownMenuItem(value: d, child: Text(d)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _weeklyPrepDay = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Seed Week 1 Starter Modules & Shelves',
                      ),
                      subtitle: const Text(
                        'Start with a small Week 1 sample and 3 discovery shelves rather than a full semester upfront.',
                      ),
                      value: _seedWeekOneStarter,
                      onChanged: (v) => setState(() => _seedWeekOneStarter = v),
                    ),
                  ],
                ),
              ),
              Step(
                title: const Text('Student Profiles'),
                isActive: _currentStep >= 1,
                state: _currentStep > 1
                    ? StepState.complete
                    : StepState.indexed,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _children
                          .map(
                            (c) => Chip(
                              avatar: const Icon(Icons.child_care, size: 18),
                              label: Text(
                                c.ageOrGrade.isEmpty
                                    ? c.name
                                    : '${c.name} (${c.ageOrGrade})',
                              ),
                              onDeleted: _children.length > 1
                                  ? () => setState(() => _children.remove(c))
                                  : null,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _childNameController,
                            decoration: const InputDecoration(
                              labelText: 'Child Name',
                              hintText: 'e.g., Maya',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _childAgeController,
                            decoration: const InputDecoration(
                              labelText: 'Age or Grade',
                              hintText: 'e.g., Age 7 • Grade 2',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _childReadingController,
                            decoration: const InputDecoration(
                              labelText: 'Reading Level',
                              hintText: 'e.g., Early Reader',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _childIndependence,
                            decoration: const InputDecoration(
                              labelText: 'Independence Level',
                              border: OutlineInputBorder(),
                            ),
                            items:
                                const [
                                      'Guided',
                                      'Semi-Independent',
                                      'Independent',
                                    ]
                                    .map(
                                      (lvl) => DropdownMenuItem(
                                        value: lvl,
                                        child: Text(lvl),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _childIndependence = v);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Preferred Learning Formats:'),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: _allFormats.map((fmt) {
                        final selected = _selectedFormats.contains(fmt);
                        return FilterChip(
                          label: Text(fmt),
                          selected: selected,
                          onSelected: (on) {
                            setState(() {
                              if (on) {
                                _selectedFormats.add(fmt);
                              } else if (_selectedFormats.length > 1) {
                                _selectedFormats.remove(fmt);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _addChild,
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text('Add Child to Family'),
                      ),
                    ),
                  ],
                ),
              ),
              Step(
                title: const Text('Learning Shortcuts'),
                isActive: _currentStep >= 2,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Add tools students open from the dashboard (such as TypingClub or Epic). Sites that block framing can still use the external fallback.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._shortcuts.map(
                      (sc) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.link),
                          title: Text(sc.title),
                          subtitle: Text('${sc.subject} • ${sc.url}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                setState(() => _shortcuts.remove(sc)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _shortcutTitleController,
                            decoration: const InputDecoration(
                              labelText: 'Shortcut Name',
                              hintText: 'e.g., Khan Academy',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _shortcutUrlController,
                            decoration: const InputDecoration(
                              labelText: 'URL',
                              hintText: 'e.g., khanacademy.org',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _shortcutSubjectController,
                            decoration: const InputDecoration(
                              labelText: 'Subject',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilterChip(
                          label: const Text('Prefer External Browser'),
                          selected: _shortcutOpenExternal,
                          onSelected: (v) =>
                              setState(() => _shortcutOpenExternal = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: _addShortcut,
                        icon: const Icon(Icons.add_link),
                        label: const Text('Add Shortcut'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

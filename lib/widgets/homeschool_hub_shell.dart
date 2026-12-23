import 'package:flutter/material.dart';

import 'package:homeschool_hub/models/header_models.dart';

import '../pages/parent_planner/parent_planner_view.dart';
import '../pages/student_hub/student_hub_view.dart';
import '../repositories/hub_repository.dart';
import 'shortcut_launcher_stage.dart';

class HomeschoolHubShell extends StatefulWidget {
  final HubRepository repository;
  final bool initialParentMode;
  final VoidCallback? onOpenFamilySetup;
  final VoidCallback? onSignOut;

  const HomeschoolHubShell({
    super.key,
    required this.repository,
    this.initialParentMode = false,
    this.onOpenFamilySetup,
    this.onSignOut,
  });

  @override
  State<HomeschoolHubShell> createState() => _HomeschoolHubShellState();
}

class _HomeschoolHubShellState extends State<HomeschoolHubShell> {
  String? _selectedChildId;
  late bool _isParentPlannerMode = widget.initialParentMode;
  Shortcut? _activeShortcut;

  late final DateTime _today = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  void _toggleModuleDone(LessonModule module, bool isDone) {
    final nextStatus = isDone ? LessonStatus.done : LessonStatus.scheduled;
    widget.repository.updateModuleStatus(module.id, nextStatus);
  }

  void _rescheduleModule(
    String childId,
    LessonModule module,
    DateTime? newDate,
  ) {
    widget.repository.rescheduleModule(
      childId: childId,
      moduleId: module.id,
      targetDate: newDate,
    );
  }

  void _pushUnfinishedForward(String childId) {
    widget.repository.pushUnfinishedForward(childId: childId, fromDate: _today);
  }

  void _openShortcut(Shortcut shortcut) {
    setState(() {
      _activeShortcut = shortcut;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_activeShortcut != null) {
      return ShortcutLauncherStage(
        shortcut: _activeShortcut!,
        onBack: () => setState(() => _activeShortcut = null),
      );
    }

    return StreamBuilder<HubSnapshot>(
      stream: widget.repository.watchHubSnapshot(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Homeschool Hub')),
            body: Center(
              child: Text('Unable to load hub data: ${snapshot.error}'),
            ),
          );
        }

        final hubData = snapshot.data ?? const HubSnapshot();
        final children = hubData.children;

        if (children.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Homeschool Hub')),
            body: Center(
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No student profiles configured yet.'),
                        if (widget.onOpenFamilySetup != null) ...[
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: widget.onOpenFamilySetup,
                            child: const Text('Open Family Setup'),
                          ),
                        ],
                      ],
                    ),
            ),
          );
        }

        final activeChildId = children.any((c) => c.id == _selectedChildId)
            ? _selectedChildId!
            : children.first.id;

        final todayModules = hubData.modulesForChildOnDate(
          activeChildId,
          _today,
        );
        final unscheduledModules = hubData.unscheduledModulesForChild(
          activeChildId,
        );
        final completedCount = todayModules.where((m) => m.isCompleted).length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Homeschool Hub'),
            actions: [
              DropdownButton<String>(
                value: activeChildId,
                underline: const SizedBox.shrink(),
                items: children
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedChildId = val);
                },
              ),
              const SizedBox(width: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Student')),
                  ButtonSegment(value: true, label: Text('Planner')),
                ],
                selected: {_isParentPlannerMode},
                onSelectionChanged: (set) {
                  setState(() => _isParentPlannerMode = set.first);
                },
              ),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                tooltip: 'Hub Options',
                onSelected: (value) {
                  if (value == 'setup') {
                    widget.onOpenFamilySetup?.call();
                  } else if (value == 'signout') {
                    widget.onSignOut?.call();
                  }
                },
                itemBuilder: (context) => [
                  if (widget.onOpenFamilySetup != null)
                    const PopupMenuItem(
                      value: 'setup',
                      child: Text('Family Setup'),
                    ),
                  if (widget.onSignOut != null)
                    const PopupMenuItem(
                      value: 'signout',
                      child: Text('Sign Out'),
                    ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: Theme.of(context).colorScheme.primaryContainer
                    .withAlpha(128),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      "Today's Focus:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('$completedCount/${todayModules.length} tasks done'),
                    ...hubData.shortcuts.map(
                      (sc) => ActionChip(
                        avatar: const Icon(Icons.launch, size: 16),
                        label: Text(sc.title),
                        onPressed: () => _openShortcut(sc),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _isParentPlannerMode
                    ? ParentPlannerView(
                        repository: widget.repository,
                        childId: activeChildId,
                        today: _today,
                        unscheduledModules: unscheduledModules,
                        onRescheduleModule: (module, newDate) =>
                            _rescheduleModule(activeChildId, module, newDate),
                        onPushUnfinishedForward: () =>
                            _pushUnfinishedForward(activeChildId),
                      )
                    : StudentHubView(
                        repository: widget.repository,
                        childId: activeChildId,
                        today: _today,
                        shortcuts: hubData.shortcuts,
                        onToggleDone: _toggleModuleDone,
                        onOpenShortcut: _openShortcut,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

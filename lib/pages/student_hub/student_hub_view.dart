import 'package:flutter/material.dart';

import 'package:homeschool_hub/models/header_models.dart';

import '../../repositories/hub_repository.dart';
import '../../widgets/discovery_shelf_card.dart';

class StudentHubView extends StatelessWidget {
  final HubRepository repository;
  final String childId;
  final DateTime today;
  final List<Shortcut> shortcuts;
  final void Function(LessonModule module, bool isDone) onToggleDone;
  final void Function(Shortcut shortcut) onOpenShortcut;

  const StudentHubView({
    super.key,
    required this.repository,
    required this.childId,
    required this.today,
    required this.shortcuts,
    required this.onToggleDone,
    required this.onOpenShortcut,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<HubSnapshot>(
      stream: repository.watchHubSnapshot(),
      builder: (context, snapshot) {
        final hubData = snapshot.data ?? const HubSnapshot();
        final todayModules = hubData.modulesForChildOnDate(childId, today);
        final activeShortcuts = shortcuts.isNotEmpty
            ? shortcuts
            : hubData.shortcuts;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Classwork & Today\'s Assignments',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (todayModules.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No assignments scheduled for today.'),
                ),
              )
            else
              ...todayModules.map((mod) {
                Shortcut? linkedShortcut;
                if (mod.shortcutId != null) {
                  for (final s in activeShortcuts) {
                    if (s.id == mod.shortcutId) {
                      linkedShortcut = s;
                      break;
                    }
                  }
                }

                final isDone = mod.isCompleted;
                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: isDone,
                      onChanged: (v) => onToggleDone(mod, v ?? false),
                    ),
                    title: Text(
                      mod.title,
                      style: TextStyle(
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(
                      '${mod.subject} • ${mod.topic} • ${mod.estimatedMinutes} min',
                    ),
                    trailing: linkedShortcut != null
                        ? FilledButton.tonalIcon(
                            onPressed: () => onOpenShortcut(linkedShortcut!),
                            icon: const Icon(Icons.open_in_new, size: 18),
                            label: Text('Open ${linkedShortcut.title}'),
                          )
                        : null,
                  ),
                );
              }),
            const SizedBox(height: 24),
            Text(
              'Discovery Shelves (Epic Lounge)',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                DiscoveryShelfCard(
                  title: 'Space & Planets',
                  subtitle: 'Science • Shelf',
                  icon: Icons.rocket_launch,
                ),
                DiscoveryShelfCard(
                  title: 'Nature & Animals',
                  subtitle: 'Science & Reading • Shelf',
                  icon: Icons.pets,
                ),
                DiscoveryShelfCard(
                  title: 'Reading & Audio',
                  subtitle: 'Library • Read-to-Me',
                  icon: Icons.menu_book,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

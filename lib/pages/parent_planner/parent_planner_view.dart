import 'package:flutter/material.dart';

import 'package:homeschool_hub/models/header_models.dart';

import '../../repositories/hub_repository.dart';

class ParentPlannerView extends StatelessWidget {
  final HubRepository repository;
  final String childId;
  final DateTime today;
  final List<LessonModule> unscheduledModules;
  final void Function(LessonModule module, DateTime? newDate)
  onRescheduleModule;
  final VoidCallback onPushUnfinishedForward;

  const ParentPlannerView({
    super.key,
    required this.repository,
    required this.childId,
    required this.today,
    required this.unscheduledModules,
    required this.onRescheduleModule,
    required this.onPushUnfinishedForward,
  });

  @override
  Widget build(BuildContext context) {
    final upcomingDays = List.generate(5, (i) => today.add(Duration(days: i)));

    return StreamBuilder<HubSnapshot>(
      stream: repository.watchHubSnapshot(),
      builder: (context, snapshot) {
        final hubData = snapshot.data ?? const HubSnapshot();
        final pool = snapshot.hasData
            ? hubData.unscheduledModulesForChild(childId)
            : unscheduledModules;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Modular Schedule & Rescheduler',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                OutlinedButton.icon(
                  onPressed: onPushUnfinishedForward,
                  icon: const Icon(Icons.fast_forward),
                  label: const Text('Push Unfinished +1 Day'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Unscheduled Pool (${pool.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            if (pool.isEmpty)
              const Text('No unscheduled modules.')
            else
              ...pool.map(
                (m) => Card(
                  child: ListTile(
                    title: Text(m.title),
                    subtitle: Text(
                      '${m.subject} • ${m.topic} • ${m.estimatedMinutes} min',
                    ),
                    trailing: TextButton(
                      onPressed: () => onRescheduleModule(m, today),
                      child: const Text('Schedule Today'),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            ...upcomingDays.map((day) {
              final dayMods = hubData.modulesForChildOnDate(childId, day);
              final totalMinutes = dayMods.fold<int>(
                0,
                (sum, mod) => sum + mod.estimatedMinutes,
              );
              final label =
                  day.year == today.year &&
                      day.month == today.month &&
                      day.day == today.day
                  ? 'Today (${day.month}/${day.day})'
                  : '${day.month}/${day.day}';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (dayMods.isNotEmpty)
                            Text(
                              '$totalMinutes min',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                      const Divider(),
                      if (dayMods.isEmpty)
                        const Text('Open day / no modules scheduled')
                      else
                        ...dayMods.map(
                          (m) => ListTile(
                            dense: true,
                            title: Text(m.title),
                            subtitle: Text(
                              '${m.subject} • ${m.estimatedMinutes} min',
                            ),
                            trailing: Wrap(
                              spacing: 6,
                              children: [
                                TextButton(
                                  onPressed: () => onRescheduleModule(
                                    m,
                                    day.add(const Duration(days: 1)),
                                  ),
                                  child: const Text('+1 Day'),
                                ),
                                TextButton(
                                  onPressed: () => onRescheduleModule(m, null),
                                  child: const Text('Unschedule'),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

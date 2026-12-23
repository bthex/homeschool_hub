import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:homeschool_hub/models/header_models.dart';

import 'hub_repository.dart';

class SupabaseHubRepository implements HubRepository {
  final SupabaseClient _client;
  final _controller = StreamController<HubSnapshot>.broadcast();

  RealtimeChannel? _channel;
  String? _cachedFamilyId;
  bool _isSubscribed = false;

  SupabaseHubRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  static String _formatDateOnly(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime _normalizeDate(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  Future<String> _resolveFamilyId({bool createIfMissing = false}) async {
    if (_cachedFamilyId != null) return _cachedFamilyId!;

    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated Supabase user found.');
    }

    final existingMember = await _client
        .from('family_members')
        .select('family_id')
        .eq('user_id', user.id)
        .limit(1)
        .maybeSingle();

    if (existingMember != null && existingMember['family_id'] != null) {
      _cachedFamilyId = existingMember['family_id'] as String;
      return _cachedFamilyId!;
    }

    if (!createIfMissing) {
      throw StateError('No family workspace found for this user.');
    }

    final createdFamily = await _client
        .from('families')
        .insert({'name': 'Our Homeschool', 'created_by': user.id})
        .select('id')
        .single();

    final familyId = createdFamily['id'] as String;

    await _client.from('family_members').insert({
      'family_id': familyId,
      'user_id': user.id,
      'role': 'parent',
    });

    _cachedFamilyId = familyId;
    return familyId;
  }

  void _ensureRealtimeSubscription(String familyId) {
    if (_isSubscribed) return;
    _isSubscribed = true;

    _channel = _client.channel('hub_family_$familyId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'child_profiles',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'family_id',
          value: familyId,
        ),
        callback: (_) => _refreshAndEmit(),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'shortcuts',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'family_id',
          value: familyId,
        ),
        callback: (_) => _refreshAndEmit(),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'lesson_modules',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'family_id',
          value: familyId,
        ),
        callback: (_) => _refreshAndEmit(),
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'schedule_slots',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'family_id',
          value: familyId,
        ),
        callback: (_) => _refreshAndEmit(),
      )
      ..subscribe();
  }

  Future<void> _refreshAndEmit() async {
    try {
      final snapshot = await getHubSnapshot();
      if (!_controller.isClosed) {
        _controller.add(snapshot);
      }
    } catch (e, st) {
      if (!_controller.isClosed) {
        _controller.addError(e, st);
      }
    }
  }

  @override
  Stream<HubSnapshot> watchHubSnapshot() async* {
    final initial = await getHubSnapshot();
    yield initial;
    yield* _controller.stream;
  }

  @override
  Future<HubSnapshot> getHubSnapshot() async {
    final familyId = await _resolveFamilyId(createIfMissing: true);
    _ensureRealtimeSubscription(familyId);

    final results = await Future.wait([
      _client
          .from('child_profiles')
          .select()
          .eq('family_id', familyId)
          .order('created_at'),
      _client
          .from('lesson_modules')
          .select()
          .eq('family_id', familyId)
          .order('created_at'),
      _client
          .from('schedule_slots')
          .select()
          .eq('family_id', familyId)
          .order('slot_order'),
      _client
          .from('shortcuts')
          .select()
          .eq('family_id', familyId)
          .order('created_at'),
    ]);

    final children = (results[0] as List<dynamic>)
        .map((row) => _childFromRow(row as Map<String, dynamic>))
        .toList();

    final modules = (results[1] as List<dynamic>)
        .map((row) => _moduleFromRow(row as Map<String, dynamic>))
        .toList();

    final slots = (results[2] as List<dynamic>)
        .map((row) => _slotFromRow(row as Map<String, dynamic>))
        .toList();

    final shortcuts = (results[3] as List<dynamic>)
        .map((row) => _shortcutFromRow(row as Map<String, dynamic>))
        .toList();

    return HubSnapshot(
      children: children,
      modules: modules,
      scheduleSlots: slots,
      shortcuts: shortcuts,
    );
  }

  @override
  Future<void> applyOnboarding(FamilyOnboardingResult result) async {
    final familyId = await _resolveFamilyId(createIfMissing: true);

    await _client
        .from('families')
        .update({
          'name': result.familyName,
          'weekly_prep_day': result.weeklyPrepDay,
        })
        .eq('id', familyId);

    final childRows = result.children
        .map(
          (c) => {
            'family_id': familyId,
            'name': c.name,
            'reading_level': c.readingLevel.isEmpty ? null : c.readingLevel,
            'independence_level': c.independenceLevel,
            'preferred_formats': c.preferredFormats,
          },
        )
        .toList();

    final insertedChildren = childRows.isEmpty
        ? <dynamic>[]
        : await _client
              .from('child_profiles')
              .insert(childRows)
              .select('id, name');

    final shortcutRows = result.shortcuts
        .map(
          (s) => {
            'family_id': familyId,
            'title': s.title,
            'url': s.url,
            'subject': s.subject,
            'note': 'Open ${s.title} (${s.subject})',
          },
        )
        .toList();

    final insertedShortcuts = shortcutRows.isEmpty
        ? <dynamic>[]
        : await _client.from('shortcuts').insert(shortcutRows).select('id');

    if (result.seedWeekOneStarter && insertedChildren.isNotEmpty) {
      final today = _normalizeDate(DateTime.now());
      final tomorrow = today.add(const Duration(days: 1));
      final firstShortcutId = insertedShortcuts.isNotEmpty
          ? insertedShortcuts.first['id'] as String
          : null;

      for (final child in insertedChildren) {
        final childId = child['id'] as String;

        final insertedMods = await _client
            .from('lesson_modules')
            .insert([
              {
                'family_id': familyId,
                'child_id': childId,
                'subject': 'Reading & Audio',
                'topic': 'Week 1 Starter',
                'title': '20-Min Discovery Shelf or Read-to-Me',
                'estimated_minutes': 20,
                'status': 'scheduled',
                'shortcut_id': firstShortcutId,
              },
              {
                'family_id': familyId,
                'child_id': childId,
                'subject': 'Core Practice',
                'topic': 'Week 1 Starter',
                'title': 'Focused Skill Check-In',
                'estimated_minutes': 20,
                'status': 'scheduled',
              },
              {
                'family_id': familyId,
                'child_id': childId,
                'subject': 'Project / Exploration',
                'topic': 'Week 1 Starter',
                'title': 'Backlog Mini-Project',
                'estimated_minutes': 25,
                'status': 'unscheduled',
              },
            ])
            .select('id, status');

        final scheduledMods = insertedMods
            .where((m) => m['status'] == 'scheduled')
            .toList();

        if (scheduledMods.isNotEmpty) {
          final slotPayload = [
            {
              'family_id': familyId,
              'child_id': childId,
              'module_id': scheduledMods[0]['id'],
              'scheduled_date': _formatDateOnly(today),
              'slot_order': 0,
            },
          ];
          if (scheduledMods.length > 1) {
            slotPayload.add({
              'family_id': familyId,
              'child_id': childId,
              'module_id': scheduledMods[1]['id'],
              'scheduled_date': _formatDateOnly(tomorrow),
              'slot_order': 0,
            });
          }
          await _client.from('schedule_slots').insert(slotPayload);
        }
      }
    }

    await _refreshAndEmit();
  }

  @override
  Future<void> upsertModule(LessonModule module) async {
    final familyId = await _resolveFamilyId(createIfMissing: true);
    await _client.from('lesson_modules').upsert({
      'id': module.id,
      'family_id': familyId,
      'child_id': module.childId,
      'subject': module.subject,
      'topic': module.topic,
      'title': module.title,
      'estimated_minutes': module.estimatedMinutes,
      'status': module.status.name,
      'shortcut_id': module.shortcutId,
      'shortcut_url': module.shortcutUrl,
      'resource_link': module.resourceLink,
      'directions': module.directions,
      'parent_feedback': module.parentFeedback,
    });
    await _refreshAndEmit();
  }

  @override
  Future<void> deleteModule(String moduleId) async {
    await _client.from('lesson_modules').delete().eq('id', moduleId);
    await _refreshAndEmit();
  }

  @override
  Future<void> updateModuleStatus(String moduleId, LessonStatus status) async {
    await _client
        .from('lesson_modules')
        .update({'status': status.name})
        .eq('id', moduleId);
    await _refreshAndEmit();
  }

  @override
  Future<void> rescheduleModule({
    required String childId,
    required String moduleId,
    required DateTime? targetDate,
  }) async {
    final familyId = await _resolveFamilyId(createIfMissing: true);

    if (targetDate == null) {
      await _client.from('schedule_slots').delete().eq('module_id', moduleId);
      await _client
          .from('lesson_modules')
          .update({'status': LessonStatus.unscheduled.name})
          .eq('id', moduleId);
      await _refreshAndEmit();
      return;
    }

    final normalized = _normalizeDate(targetDate);
    final dateStr = _formatDateOnly(normalized);

    final existingSlots = await _client
        .from('schedule_slots')
        .select('id')
        .eq('child_id', childId)
        .eq('scheduled_date', dateStr);

    await _client.from('schedule_slots').upsert({
      'family_id': familyId,
      'child_id': childId,
      'module_id': moduleId,
      'scheduled_date': dateStr,
      'slot_order': (existingSlots as List).length,
    }, onConflict: 'module_id');

    await _client
        .from('lesson_modules')
        .update({'status': LessonStatus.scheduled.name})
        .eq('id', moduleId)
        .not('status', 'in', '(done,reviewed)');

    await _refreshAndEmit();
  }

  @override
  Future<void> pushUnfinishedForward({
    required String childId,
    required DateTime fromDate,
  }) async {
    final familyId = await _resolveFamilyId(createIfMissing: true);
    await _client.rpc(
      'push_unfinished_forward',
      params: {
        'p_family_id': familyId,
        'p_child_id': childId,
        'p_from_date': _formatDateOnly(_normalizeDate(fromDate)),
      },
    );
    await _refreshAndEmit();
  }

  @override
  Future<void> upsertShortcut(Shortcut shortcut) async {
    final familyId = await _resolveFamilyId(createIfMissing: true);
    await _client.from('shortcuts').upsert({
      'id': shortcut.id,
      'family_id': familyId,
      'title': shortcut.title,
      'url': shortcut.url,
      'subject': shortcut.subject,
      'note': shortcut.note,
    });
    await _refreshAndEmit();
  }

  @override
  Future<void> deleteShortcut(String shortcutId) async {
    await _client.from('shortcuts').delete().eq('id', shortcutId);
    await _refreshAndEmit();
  }

  ChildProfile _childFromRow(Map<String, dynamic> row) => ChildProfile(
    id: row['id'] as String,
    name: row['name'] as String,
    age: row['age'] as int?,
    readingLevel: row['reading_level'] as String?,
    independenceLevel: row['independence_level'] as String?,
    preferredFormats: List<String>.from(row['preferred_formats'] ?? const []),
  );

  LessonModule _moduleFromRow(Map<String, dynamic> row) => LessonModule(
    id: row['id'] as String,
    childId: row['child_id'] as String,
    subject: row['subject'] as String,
    topic: row['topic'] as String,
    title: row['title'] as String,
    estimatedMinutes: row['estimated_minutes'] as int? ?? 15,
    status: LessonStatus.values.firstWhere(
      (e) => e.name == row['status'],
      orElse: () => LessonStatus.unscheduled,
    ),
    shortcutId: row['shortcut_id'] as String?,
    shortcutUrl: row['shortcut_url'] as String?,
    resourceLink: row['resource_link'] as String?,
    directions: row['directions'] as String?,
    parentFeedback: row['parent_feedback'] as String?,
  );

  ScheduleSlot _slotFromRow(Map<String, dynamic> row) => ScheduleSlot(
    id: row['id'] as String,
    childId: row['child_id'] as String,
    moduleId: row['module_id'] as String,
    scheduledDate: DateTime.parse(row['scheduled_date'] as String),
    slotOrder: row['slot_order'] as int? ?? 0,
    timeBlockLabel: row['time_block_label'] as String?,
  );

  Shortcut _shortcutFromRow(Map<String, dynamic> row) => Shortcut(
    id: row['id'] as String,
    title: row['title'] as String,
    url: row['url'] as String,
    subject: row['subject'] as String,
    note: row['note'] as String? ?? '',
  );

  @override
  void dispose() {
    if (_channel != null) {
      _client.removeChannel(_channel!);
    }
    _controller.close();
  }
}

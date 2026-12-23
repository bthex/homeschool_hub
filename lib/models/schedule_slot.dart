class ScheduleSlot {
  final String id;
  final String childId;
  final String moduleId;
  final DateTime scheduledDate;
  final int slotOrder;
  final String? timeBlockLabel;

  const ScheduleSlot({
    required this.id,
    required this.childId,
    required this.moduleId,
    required this.scheduledDate,
    this.slotOrder = 0,
    this.timeBlockLabel,
  });

  ScheduleSlot copyWith({
    String? id,
    String? childId,
    String? moduleId,
    DateTime? scheduledDate,
    int? slotOrder,
    String? timeBlockLabel,
  }) {
    return ScheduleSlot(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      moduleId: moduleId ?? this.moduleId,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      slotOrder: slotOrder ?? this.slotOrder,
      timeBlockLabel: timeBlockLabel ?? this.timeBlockLabel,
    );
  }
}

class DemoModule {
  final String id;
  final String childId;
  final String subject;
  final String topic;
  final String title;
  final int minutes;
  final String? shortcutId;
  bool isDone;
  DateTime? scheduledDate;

  DemoModule({
    required this.id,
    required this.childId,
    required this.subject,
    required this.topic,
    required this.title,
    required this.minutes,
    this.shortcutId,
    this.isDone = false,
    this.scheduledDate,
  });
}

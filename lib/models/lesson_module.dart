enum LessonStatus {
  unscheduled,
  scheduled,
  inProgress,
  turnedIn,
  reviewed,
  done,
  carriedOver,
}

class LessonModule {
  final String id;
  final String childId;
  final String subject;
  final String topic;
  final String title;
  final int estimatedMinutes;
  final LessonStatus status;
  final String? shortcutId;
  final String? shortcutUrl;
  final String? resourceLink;
  final String? directions;
  final String? parentFeedback;

  const LessonModule({
    required this.id,
    required this.childId,
    required this.subject,
    required this.topic,
    required this.title,
    required this.estimatedMinutes,
    this.status = LessonStatus.unscheduled,
    this.shortcutId,
    this.shortcutUrl,
    this.resourceLink,
    this.directions,
    this.parentFeedback,
  });

  bool get isCompleted =>
      status == LessonStatus.done || status == LessonStatus.reviewed;

  LessonModule copyWith({
    String? id,
    String? childId,
    String? subject,
    String? topic,
    String? title,
    int? estimatedMinutes,
    LessonStatus? status,
    String? shortcutId,
    String? shortcutUrl,
    String? resourceLink,
    String? directions,
    String? parentFeedback,
  }) {
    return LessonModule(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      title: title ?? this.title,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      status: status ?? this.status,
      shortcutId: shortcutId ?? this.shortcutId,
      shortcutUrl: shortcutUrl ?? this.shortcutUrl,
      resourceLink: resourceLink ?? this.resourceLink,
      directions: directions ?? this.directions,
      parentFeedback: parentFeedback ?? this.parentFeedback,
    );
  }
}

class Shortcut {
  final String id;
  final String title;
  final String url;
  final String subject;
  final String note;

  const Shortcut({
    required this.id,
    required this.title,
    required this.url,
    required this.subject,
    this.note = '',
  });

  Shortcut copyWith({
    String? id,
    String? title,
    String? url,
    String? subject,
    String? note,
  }) {
    return Shortcut(
      id: id ?? this.id,
      title: title ?? this.title,
      url: url ?? this.url,
      subject: subject ?? this.subject,
      note: note ?? this.note,
    );
  }
}

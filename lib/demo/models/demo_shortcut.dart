class DemoShortcut {
  final String id;
  final String title;
  final String url;
  final String subject;
  final String note;
  final bool openExternal;

  const DemoShortcut({
    required this.id,
    required this.title,
    required this.url,
    required this.subject,
    required this.note,
    this.openExternal = false,
  });
}

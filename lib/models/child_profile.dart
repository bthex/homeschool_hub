class ChildProfile {
  final String id;
  final String name;
  final int? age;
  final String? readingLevel;
  final String? independenceLevel;
  final List<String> preferredFormats;

  const ChildProfile({
    required this.id,
    required this.name,
    this.age,
    this.readingLevel,
    this.independenceLevel,
    this.preferredFormats = const [],
  });

  ChildProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? readingLevel,
    String? independenceLevel,
    List<String>? preferredFormats,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      readingLevel: readingLevel ?? this.readingLevel,
      independenceLevel: independenceLevel ?? this.independenceLevel,
      preferredFormats: preferredFormats ?? this.preferredFormats,
    );
  }
}

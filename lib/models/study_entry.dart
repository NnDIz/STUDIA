class StudyEntry {
  const StudyEntry({
    required this.id,
    required this.text,
    required this.createdAt,
    this.completed = false,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final bool completed;

  StudyEntry copyWith({String? text, bool? completed}) => StudyEntry(
        id: id,
        text: text ?? this.text,
        createdAt: createdAt,
        completed: completed ?? this.completed,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'completed': completed,
      };

  factory StudyEntry.fromJson(Map<String, dynamic> json) => StudyEntry(
        id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
        text: json['text'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        completed: json['completed'] as bool? ?? false,
      );

  factory StudyEntry.create(String text) => StudyEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        createdAt: DateTime.now(),
      );
}

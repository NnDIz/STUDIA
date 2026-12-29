class FocusSession {
  const FocusSession({
    required this.id,
    required this.minutes,
    required this.completedAt,
  });

  final String id;
  final int minutes;
  final DateTime completedAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'minutes': minutes,
        'completedAt': completedAt.toIso8601String(),
      };

  factory FocusSession.fromJson(Map<String, dynamic> json) => FocusSession(
        id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
        minutes: (json['minutes'] as num?)?.toInt() ?? 0,
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
      );

  factory FocusSession.create(int minutes) => FocusSession(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        minutes: minutes,
        completedAt: DateTime.now(),
      );
}

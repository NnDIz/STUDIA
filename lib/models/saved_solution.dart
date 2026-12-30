class SavedSolution {
  const SavedSolution({
    required this.id,
    required this.question,
    required this.answer,
    required this.subject,
    required this.mode,
    required this.createdAt,
  });

  final String id;
  final String question;
  final String answer;
  final String subject;
  final String mode;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'question': question,
        'answer': answer,
        'subject': subject,
        'mode': mode,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SavedSolution.fromJson(Map<String, dynamic> json) => SavedSolution(
        id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
        question: json['question'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
        subject: json['subject'] as String? ?? 'Автоопределение',
        mode: json['mode'] as String? ?? 'Пошаговое решение',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );

  factory SavedSolution.create({
    required String question,
    required String answer,
    required String subject,
    required String mode,
  }) {
    final now = DateTime.now();
    return SavedSolution(
      id: now.microsecondsSinceEpoch.toString(),
      question: question,
      answer: answer,
      subject: subject,
      mode: mode,
      createdAt: now,
    );
  }
}

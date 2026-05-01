class Question {
  final int id;
  final String question;
  final String category;
  final String difficulty;
  final List<String> answers;      // non-null answer texts
  final List<String> answerKeys;   // matching keys e.g. "answer_a"
  final String correctKey;         // e.g. "answer_a"

  const Question({
    required this.id,
    required this.question,
    required this.category,
    required this.difficulty,
    required this.answers,
    required this.answerKeys,
    required this.correctKey,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'] as Map<String, dynamic>? ?? {};
    final correctAnswers =
        json['correct_answers'] as Map<String, dynamic>? ?? {};

    final keys = <String>[];
    final texts = <String>[];
    for (final entry in rawAnswers.entries) {
      final text = entry.value as String?;
      if (text != null && text.isNotEmpty) {
        keys.add(entry.key);       // e.g. "answer_a"
        texts.add(text);
      }
    }

    // Find which key is correct.
    String correctKey = keys.isNotEmpty ? keys.first : '';
    for (final entry in correctAnswers.entries) {
      if (entry.value == 'true') {
        // correct_answers key is "answer_a_correct" → strip "_correct"
        correctKey =
            entry.key.replaceAll('_correct', '');
        break;
      }
    }

    return Question(
      id: json['id'] as int? ?? 0,
      question: json['question'] as String? ?? '',
      category: json['category'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      answers: texts,
      answerKeys: keys,
      correctKey: correctKey,
    );
  }

  String get correctText {
    final idx = answerKeys.indexOf(correctKey);
    return idx >= 0 ? answers[idx] : '';
  }
}

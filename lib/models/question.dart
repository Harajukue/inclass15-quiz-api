class Question {
  final int id;
  final String question;
  final String category;
  final String difficulty;
  final List<String> answers;
  final List<String> answerKeys;
  final String correctKey;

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
        keys.add(entry.key);
        texts.add(text);
      }
    }

    String correctKey = keys.isNotEmpty ? keys.first : '';
    for (final entry in correctAnswers.entries) {
      if (entry.value == 'true') {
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

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/question.dart';

const String _apiKey = String.fromEnvironment(
  'QUIZ_API_KEY',
  defaultValue: 'qa_sk_294ed400c1afbc68c46ac60fb88aeca75d818c23',
);

class TriviaService {
  static const _base = 'https://quizapi.io/api/v1/questions';

  Future<List<Question>> fetchQuestions({
    int limit = 10,
    String category = 'Programming',
    String difficulty = 'Easy',
  }) async {
    final uri = Uri.parse(_base).replace(queryParameters: {
      'limit': '$limit',
      'category': category,
      'difficulty': difficulty,
      'type': 'Multiple_Choice',
      'random_correct_answer': '1',
    });

    final response = await http.get(
      uri,
      headers: {'X-Api-Key': _apiKey},
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('API error ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);

    // API returns a plain JSON array.
    final List<dynamic> list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map && decoded['data'] is List) {
      list = decoded['data'] as List;
    } else {
      throw Exception('Unexpected API response format');
    }

    return list
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .where((q) => q.answers.length >= 2)
        .toList();
  }
}

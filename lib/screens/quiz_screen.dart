import 'dart:math';
import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/trivia_service.dart';
import 'results_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final TriviaService _service = TriviaService();

  List<Question> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  bool _isLoading = true;
  String? _error;

  // Per-question state
  String? _selectedKey;        // answer key the user tapped
  bool _answered = false;
  List<int> _shuffledIndices = []; // shuffled once per question

  String _category = 'Programming';
  String _difficulty = 'Easy';

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _questions = [];
      _currentIndex = 0;
      _score = 0;
    });
    try {
      final qs = await _service.fetchQuestions(
          category: _category, difficulty: _difficulty);
      if (qs.isEmpty) throw Exception('No questions returned');
      setState(() {
        _questions = qs;
        _isLoading = false;
        _shuffleForCurrent();
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  void _shuffleForCurrent() {
    final q = _questions[_currentIndex];
    _shuffledIndices =
        List.generate(q.answers.length, (i) => i)..shuffle(Random());
    _selectedKey = null;
    _answered = false;
  }

  void _onAnswer(String key) {
    if (_answered) return;
    final q = _questions[_currentIndex];
    final correct = key == q.correctKey;
    setState(() {
      _selectedKey = key;
      _answered = true;
      if (correct) _score++;
    });
  }

  void _next() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _shuffleForCurrent();
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultsScreen(
            score: _score,
            total: _questions.length,
            onRestart: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const QuizScreen()),
              );
            },
          ),
        ),
      );
    }
  }

  Color _buttonColor(String key, ColorScheme scheme) {
    if (!_answered) return scheme.surfaceContainerHighest;
    final q = _questions[_currentIndex];
    if (key == q.correctKey) return Colors.green.shade400;
    if (key == _selectedKey) return Colors.red.shade400;
    return scheme.surfaceContainerHighest;
  }

  Color _buttonTextColor(String key, ColorScheme scheme) {
    if (!_answered) return scheme.onSurface;
    final q = _questions[_currentIndex];
    if (key == q.correctKey || key == _selectedKey) return Colors.white;
    return scheme.onSurface.withOpacity(0.5);
  }

  Widget _feedbackIcon(String key) {
    if (!_answered) return const SizedBox.shrink();
    final q = _questions[_currentIndex];
    if (key == q.correctKey) {
      return Image.asset('assets/icons/correct.png', width: 22, height: 22);
    }
    if (key == _selectedKey) {
      return Image.asset('assets/icons/wrong.png', width: 22, height: 22);
    }
    return const SizedBox(width: 22);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (_isLoading) return _buildLoading(scheme);
    if (_error != null) return _buildError(scheme);

    final q = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        actions: [
          // Settings: category + difficulty picker
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune),
            onSelected: (val) {
              final parts = val.split('|');
              setState(() {
                _category = parts[0];
                _difficulty = parts[1];
              });
              _loadQuestions();
            },
            itemBuilder: (_) => [
              for (final cat in ['Programming', 'Linux', 'DevOps', 'Docker'])
                for (final diff in ['Easy', 'Medium', 'Hard'])
                  PopupMenuItem(
                    value: '$cat|$diff',
                    child: Text('$cat · $diff'),
                  ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _questions.length,
            minHeight: 6,
            backgroundColor: scheme.onSurface.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question counter + meta
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Q ${_currentIndex + 1} of ${_questions.length}',
                        style: TextStyle(
                            color: scheme.primary,
                            fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          Chip(
                            label: Text(q.difficulty,
                                style: const TextStyle(fontSize: 11)),
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(width: 6),
                          Chip(
                            label: Text(q.category,
                                style: const TextStyle(fontSize: 11)),
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Question text
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      q.question,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w500,
                          height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Answer buttons (shuffled)
                  ...List.generate(_shuffledIndices.length, (i) {
                    final idx = _shuffledIndices[i];
                    final key = q.answerKeys[idx];
                    final text = q.answers[idx];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: _buttonColor(key, scheme),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: scheme.outline.withOpacity(0.3)),
                        ),
                        child: InkWell(
                          onTap: _answered ? null : () => _onAnswer(key),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                _feedbackIcon(key),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    text,
                                    style: TextStyle(
                                        fontSize: 15,
                                        color: _buttonTextColor(key, scheme)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 8),

                  // Next button — only visible after answering
                  if (_answered)
                    FilledButton.icon(
                      onPressed: _next,
                      icon: Icon(_currentIndex < _questions.length - 1
                          ? Icons.arrow_forward
                          : Icons.flag),
                      label: Text(_currentIndex < _questions.length - 1
                          ? 'Next Question'
                          : 'See Results'),
                      style: FilledButton.styleFrom(
                          padding:
                              const EdgeInsets.symmetric(vertical: 14)),
                    ),
                ],
              ),
            ),
          ),

          // Score bar
          Container(
            color: scheme.surfaceContainerHighest,
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star, color: Colors.amber, size: 18),
                const SizedBox(width: 6),
                Text('Score: $_score / ${_currentIndex + (_answered ? 1 : 0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading(ColorScheme scheme) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Loading asset — gives visual state cue
            Image.asset('assets/images/loading.png', width: 80, height: 80),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Fetching questions…',
                style: TextStyle(
                    color: scheme.onSurface.withOpacity(0.6))),
          ],
        ),
      ),
    );
  }

  Widget _buildError(ColorScheme scheme) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wifi_off_rounded,
                  size: 64, color: scheme.error),
              const SizedBox(height: 16),
              Text('Failed to load questions',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: scheme.error)),
              const SizedBox(height: 8),
              Text(_error ?? 'Unknown error',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: scheme.onSurface.withOpacity(0.6))),
              const SizedBox(height: 28),
              FilledButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                onPressed: _loadQuestions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

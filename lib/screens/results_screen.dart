import 'package:flutter/material.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.score,
    required this.total,
    required this.onRestart,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pct = total > 0 ? score / total : 0.0;
    final grade = pct >= 0.8
        ? '🏆 Excellent!'
        : pct >= 0.6
            ? '👍 Good job!'
            : '📚 Keep practicing!';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [scheme.primaryContainer, scheme.surface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Trophy asset — signals completion and motivates replay
                  Image.asset('assets/images/trophy.png',
                      width: 100, height: 100),
                  const SizedBox(height: 16),
                  Text(
                    'Quiz Complete!',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(grade,
                      style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$score / $total',
                          style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: scheme.primary),
                        ),
                        Text('correct answers',
                            style: TextStyle(
                                color: scheme.onSurface.withOpacity(0.6))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: pct,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor:
                        scheme.onSurface.withOpacity(0.1),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                  const SizedBox(height: 48),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.replay),
                      label: const Text('Play Again',
                          style: TextStyle(fontSize: 16)),
                      onPressed: onRestart,
                      style: FilledButton.styleFrom(
                          padding:
                              const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

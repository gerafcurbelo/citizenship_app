// lib/features/n400/presentation/widgets/progress_indicator_widget.dart

import 'package:flutter/material.dart';

class ProgressIndicatorWidget extends StatelessWidget {
  final int totalQuestions;
  final int answeredQuestions;
  final double averageScore;
  final String? currentTheme;

  const ProgressIndicatorWidget({
    super.key,
    required this.totalQuestions,
    required this.answeredQuestions,
    required this.averageScore,
    this.currentTheme,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalQuestions > 0
        ? (answeredQuestions / totalQuestions * 100).toInt()
        : 0;

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.trending_up, color: Colors.blue, size: 28),
                const SizedBox(width: 12),
                Text(
                  currentTheme ?? 'Progreso General',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Progress bar
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Preguntas completadas',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '$answeredQuestions / $totalQuestions',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress / 100,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getColorForProgress(progress),
                        ),
                        minHeight: 8,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$progress%',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Promedio',
                    '${averageScore.toStringAsFixed(0)}%',
                    Icons.grade,
                    _getColorForScore(averageScore),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Restantes',
                    '${totalQuestions - answeredQuestions}',
                    Icons.pending,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            // Mensaje motivacional
            if (progress > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getColorForProgress(progress).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getIconForProgress(progress),
                      color: _getColorForProgress(progress),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getMessageForProgress(progress),
                        style: TextStyle(
                          color: _getColorForProgress(progress),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForProgress(int progress) {
    if (progress >= 80) return Colors.green;
    if (progress >= 50) return Colors.blue;
    if (progress >= 25) return Colors.orange;
    return Colors.grey;
  }

  Color _getColorForScore(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  IconData _getIconForProgress(int progress) {
    if (progress >= 80) return Icons.celebration;
    if (progress >= 50) return Icons.thumb_up;
    if (progress >= 25) return Icons.trending_up;
    return Icons.start;
  }

  String _getMessageForProgress(int progress) {
    if (progress >= 100) return '¡Felicitaciones! Has completado todas las preguntas';
    if (progress >= 80) return '¡Excelente progreso! Estás casi listo';
    if (progress >= 50) return '¡Buen trabajo! Vas por la mitad';
    if (progress >= 25) return '¡Sigue así! Has comenzado bien';
    return '¡Comenzaste! Continúa practicando';
  }
}
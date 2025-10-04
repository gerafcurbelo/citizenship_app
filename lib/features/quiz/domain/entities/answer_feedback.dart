// lib/features/quiz/domain/entities/answer_feedback.dart
import 'package:citizenship_app/features/quiz/domain/entities/evaluation.dart';

class AnswerFeedback {
  final Evaluation evaluation; // 👈 Changed from bool
  final String feedback;

  AnswerFeedback({required this.evaluation, required this.feedback});
}
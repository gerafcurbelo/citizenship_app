// lib/features/quiz/domain/usecases/check_written_answer.dart

import 'package:dartz/dartz.dart' as dartz;
import 'package:citizenship_app/features/quiz/domain/entities/answer_feedback.dart';
import 'package:citizenship_app/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class CheckWrittenAnswer {
  final QuizRepository repository;

  CheckWrittenAnswer(this.repository);

  Future<dartz.Either<Failure, AnswerFeedback>> call({
    required String context,
    required String questionText,
    required List<String> acceptableAnswers,
    required String userAnswer,
  }) {
    return repository.checkWrittenAnswer(
      context: context,
      questionText: questionText,
      acceptableAnswers: acceptableAnswers,
      userAnswer: userAnswer,
    );
  }
}
// lib/features/n400/domain/usecases/get_questions_by_theme.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_questions_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class GetQuestionsByTheme {
  final N400QuestionsRepository repository;

  GetQuestionsByTheme(this.repository);

  Future<Either<DataFailure, List<N400QuestionEntity>>> call(String theme) {
    return repository.getQuestionsByTheme(theme);
  }
}
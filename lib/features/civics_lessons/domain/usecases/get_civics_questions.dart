// lib/features/civics_lessons/domain/usecases/get_civics_questions.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/domain/repositories/civics_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class GetCivicsQuestions {
  final CivicsRepository repository;

  GetCivicsQuestions(this.repository);

  Future<Either<DataFailure, List<QuestionEntity>>> call() {
    return repository.getCivicsQuestions();
  }
}
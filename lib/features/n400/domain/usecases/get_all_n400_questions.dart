// lib/features/n400/domain/usecases/get_all_n400_questions.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_questions_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class GetAllN400Questions {
  final N400QuestionsRepository repository;

  GetAllN400Questions(this.repository);

  Future<Either<DataFailure, List<N400QuestionEntity>>> call() {
    return repository.getAllQuestions();
  }
}
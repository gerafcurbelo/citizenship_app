// lib/features/n400/domain/usecases/get_n400_themes.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_questions_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class GetN400Themes {
  final N400QuestionsRepository repository;

  GetN400Themes(this.repository);

  Future<Either<DataFailure, List<String>>> call() {
    return repository.getAllThemes();
  }
}
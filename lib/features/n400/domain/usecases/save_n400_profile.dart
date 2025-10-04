// lib/features/n400/domain/usecases/save_n400_profile.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_profile_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class SaveN400Profile {
  final N400ProfileRepository repository;

  SaveN400Profile(this.repository);

  Future<Either<DataFailure, void>> call({
    required String userId,
    required Map<String, dynamic> wizardResponses,
  }) {
    return repository.saveN400Profile(userId, wizardResponses);
  }
}
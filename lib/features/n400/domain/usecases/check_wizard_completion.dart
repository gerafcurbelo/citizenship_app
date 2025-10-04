// lib/features/n400/domain/usecases/check_wizard_completion.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_profile_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class CheckWizardCompletion {
  final N400ProfileRepository repository;

  CheckWizardCompletion(this.repository);

  Future<Either<DataFailure, bool>> call(String userId) {
    return repository.hasCompletedWizard(userId);
  }
}
// lib/features/n400/domain/usecases/update_n400_profile.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_profile_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class UpdateN400Profile {
  final N400ProfileRepository repository;

  UpdateN400Profile(this.repository);

  Future<Either<DataFailure, void>> call({
    required String userId,
    required Map<String, dynamic> updates,
  }) {
    return repository.updateN400Profile(userId, updates);
  }
}
// lib/features/n400/domain/usecases/get_n400_profile.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_profile_entity.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_profile_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class GetN400Profile {
  final N400ProfileRepository repository;

  GetN400Profile(this.repository);

  Future<Either<DataFailure, N400ProfileEntity>> call(String userId) {
    return repository.getN400Profile(userId);
  }
}

// lib/features/auth/domain/usecases/get_user_profile.dart
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/auth/domain/entities/user_entity.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class GetUserProfile {
  final AuthRepository repository;

  GetUserProfile(this.repository);

  Future<Either<AuthFailure, UserEntity>> call(String uid) {
    return repository.getUserProfile(uid);
  }
}
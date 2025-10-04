// lib/features/auth/domain/usecases/sign_out.dart
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class SignOut {
  final AuthRepository repository;

  SignOut(this.repository);

  Future<Either<AuthFailure, void>> call() {
    return repository.signOut();
  }
}
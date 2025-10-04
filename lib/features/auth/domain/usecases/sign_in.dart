// lib/features/auth/domain/usecases/sign_in.dart
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class SignIn {
  final AuthRepository repository;

  SignIn(this.repository);

  Future<Either<AuthFailure, void>> call({
    required String email,
    required String password,
  }) {
    return repository.signIn(email: email, password: password);
  }
}
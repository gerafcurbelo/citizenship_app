
// lib/features/auth/domain/usecases/sign_in_with_google.dart
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class SignInWithGoogle {
  final AuthRepository repository;

  SignInWithGoogle(this.repository);

  Future<Either<AuthFailure, void>> call() {
    return repository.signInWithGoogle();
  }
}

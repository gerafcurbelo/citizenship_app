// lib/features/auth/domain/usecases/sign_up.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class SignUp {
  final AuthRepository repository;

  SignUp(this.repository);

  /// Ejecuta el registro de un nuevo usuario
  /// 🆕 Ahora requiere firstName y fullAddress
  Future<Either<AuthFailure, void>> call({
    required String email,
    required String password,
    required String firstName, // 🆕
    required String fullAddress, // 🆕
  }) {
    return repository.signUp(
      email: email,
      password: password,
      firstName: firstName,
      fullAddress: fullAddress,
    );
  }
}
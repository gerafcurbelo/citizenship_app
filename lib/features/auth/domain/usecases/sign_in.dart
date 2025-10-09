// lib/features/auth/domain/usecases/sign_in.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/helpers/validators.dart'; // 🆕 IMPORT

/// Caso de uso para iniciar sesión con email y contraseña
/// 
/// Este UseCase valida las credenciales antes de llamar al repositorio,
/// proporcionando una capa adicional de validación en el dominio.
/// 
/// Returns:
/// - [Right(void)] si el inicio de sesión es exitoso
/// - [Left(ValidationFailure)] si los datos de entrada no son válidos
/// - [Left(AuthFailure)] si hay un error de autenticación
class SignIn {
  final AuthRepository repository;

  SignIn(this.repository);

  /// Ejecuta el inicio de sesión
  /// 
  /// [email] debe ser un email válido
  /// [password] debe tener al menos 6 caracteres
  Future<Either<Failure, void>> call({
    required String email,
    required String password,
  }) async {
    // 🆕 VALIDACIÓN 1: Email
    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return Left(ValidationFailure(
        message: emailError,
        code: 'invalid-email',
      ));
    }

    // 🆕 VALIDACIÓN 2: Password
    final passwordError = Validators.validatePassword(password);
    if (passwordError != null) {
      return Left(ValidationFailure(
        message: passwordError,
        code: 'invalid-password',
      ));
    }

    // 🆕 VALIDACIÓN 3: Sanitizar inputs (trim whitespace)
    final sanitizedEmail = email.trim().toLowerCase();
    final sanitizedPassword = password.trim();

    // 🆕 VALIDACIÓN 4: Verificar que no estén vacíos después de sanitizar
    if (sanitizedEmail.isEmpty) {
      return const Left(ValidationFailure(
        message: 'El email no puede estar vacío',
        code: 'empty-email',
      ));
    }

    if (sanitizedPassword.isEmpty) {
      return const Left(ValidationFailure(
        message: 'La contraseña no puede estar vacía',
        code: 'empty-password',
      ));
    }

    // ✅ Validaciones pasadas - llamar al repositorio
    final result = await repository.signIn(
      email: sanitizedEmail,
      password: sanitizedPassword,
    );

    // Convertir AuthFailure a tipo correcto si es necesario
    return result.fold(
      (failure) => Left(failure),
      (success) => Right(success),
    );
  }
}
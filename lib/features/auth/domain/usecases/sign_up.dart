// lib/features/auth/domain/usecases/sign_up.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/helpers/validators.dart'; // 🆕 IMPORT
import 'package:citizenship_app/core/helpers/address_helper.dart'; // 🆕 IMPORT

/// Caso de uso para registrar un nuevo usuario
/// 
/// Este UseCase valida todos los datos antes de crear la cuenta,
/// proporcionando una capa adicional de validación en el dominio.
/// 
/// Validaciones incluidas:
/// - Email válido y bien formado
/// - Contraseña con mínimo 6 caracteres
/// - Nombre con mínimo 2 caracteres
/// - Dirección completa con estado y ZIP code válidos
/// 
/// Returns:
/// - [Right(void)] si el registro es exitoso
/// - [Left(ValidationFailure)] si los datos de entrada no son válidos
/// - [Left(AuthFailure)] si hay un error de autenticación
class SignUp {
  final AuthRepository repository;

  SignUp(this.repository);

  /// Ejecuta el registro de un nuevo usuario
  /// 
  /// [email] debe ser un email válido
  /// [password] debe tener al menos 6 caracteres
  /// [firstName] debe tener al menos 2 caracteres
  /// [fullAddress] debe incluir estado y ZIP code válidos
  Future<Either<Failure, void>> call({
    required String email,
    required String password,
    required String firstName,
    required String fullAddress,
  }) async {
    // ============================================================================
    // VALIDACIÓN 1: EMAIL
    // ============================================================================
    final emailError = Validators.validateEmail(email);
    if (emailError != null) {
      return Left(ValidationFailure(
        message: emailError,
        code: 'invalid-email',
      ));
    }

    // ============================================================================
    // VALIDACIÓN 2: PASSWORD
    // ============================================================================
    final passwordError = Validators.validatePassword(password);
    if (passwordError != null) {
      return Left(ValidationFailure(
        message: passwordError,
        code: 'invalid-password',
      ));
    }

    // ============================================================================
    // VALIDACIÓN 3: FIRST NAME
    // ============================================================================
    final nameError = Validators.validateName(firstName);
    if (nameError != null) {
      return Left(ValidationFailure(
        message: nameError,
        code: 'invalid-name',
      ));
    }

    // ============================================================================
    // VALIDACIÓN 4: FULL ADDRESS (formato completo)
    // ============================================================================
    final addressValidation = AddressHelper.validateAddress(fullAddress);
    if (!addressValidation.isValid) {
      return Left(ValidationFailure(
        message: addressValidation.errorMessage ?? 'Dirección inválida',
        code: 'invalid-address',
      ));
    }

    // Verificar que se hayan extraído los datos críticos
    if (addressValidation.stateCode == null) {
      return const Left(ValidationFailure(
        message: 'La dirección debe incluir un código de estado válido (ej: FL, CA, NY)',
        code: 'missing-state-code',
      ));
    }

    if (addressValidation.zipCode == null) {
      return const Left(ValidationFailure(
        message: 'La dirección debe incluir un ZIP code válido de 5 dígitos',
        code: 'missing-zip-code',
      ));
    }

    // ============================================================================
    // SANITIZACIÓN DE INPUTS
    // ============================================================================
    final sanitizedEmail = email.trim().toLowerCase();
    final sanitizedPassword = password.trim();
    final sanitizedFirstName = _capitalizeName(firstName.trim());
    final sanitizedAddress = fullAddress.trim();

    // ============================================================================
    // VALIDACIÓN POST-SANITIZACIÓN
    // ============================================================================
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

    if (sanitizedFirstName.isEmpty) {
      return const Left(ValidationFailure(
        message: 'El nombre no puede estar vacío',
        code: 'empty-name',
      ));
    }

    if (sanitizedAddress.isEmpty) {
      return const Left(ValidationFailure(
        message: 'La dirección no puede estar vacía',
        code: 'empty-address',
      ));
    }

    // ============================================================================
    // VALIDACIONES ADICIONALES DE SEGURIDAD
    // ============================================================================

    // Verificar que el nombre no contenga números
    if (RegExp(r'\d').hasMatch(sanitizedFirstName)) {
      return const Left(ValidationFailure(
        message: 'El nombre no puede contener números',
        code: 'name-contains-numbers',
      ));
    }

    // Verificar que el password no sea demasiado común
    if (_isCommonPassword(sanitizedPassword)) {
      return const Left(ValidationFailure(
        message: 'Esta contraseña es muy común. Por favor usa una más segura',
        code: 'common-password',
      ));
    }

    // ✅ TODAS LAS VALIDACIONES PASADAS - llamar al repositorio
    final result = await repository.signUp(
      email: sanitizedEmail,
      password: sanitizedPassword,
      firstName: sanitizedFirstName,
      fullAddress: sanitizedAddress,
    );

    // Convertir el resultado
    return result.fold(
      (failure) => Left(failure),
      (success) => Right(success),
    );
  }

  // ==========================================================================
  // MÉTODOS AUXILIARES PRIVADOS
  // ==========================================================================

  /// Capitaliza correctamente un nombre
  /// 
  /// Ejemplos:
  /// - "john" → "John"
  /// - "MARY" → "Mary"
  /// - "jean-paul" → "Jean-Paul"
  /// - "maría josé" → "María José"
  String _capitalizeName(String name) {
    if (name.isEmpty) return name;

    // Dividir por espacios y guiones
    final parts = name.split(RegExp(r'[\s\-]'));
    
    final capitalized = parts.map((part) {
      if (part.isEmpty) return part;
      return part[0].toUpperCase() + part.substring(1).toLowerCase();
    }).toList();

    // Reconstruir preservando los separadores originales
    String result = name;
    for (int i = 0; i < parts.length; i++) {
      result = result.replaceFirst(
        RegExp(parts[i], caseSensitive: false),
        capitalized[i],
      );
    }

    return result;
  }

  /// Verifica si una contraseña está en la lista de contraseñas comunes
  /// 
  /// Lista basada en las 20 contraseñas más comunes según estudios de seguridad
  bool _isCommonPassword(String password) {
    const commonPasswords = [
      '123456',
      'password',
      '12345678',
      'qwerty',
      '123456789',
      '12345',
      '1234',
      '111111',
      '1234567',
      'dragon',
      '123123',
      'baseball',
      'iloveyou',
      'trustno1',
      '1234567890',
      'sunshine',
      'master',
      'welcome',
      'shadow',
      'ashley',
      'football',
      'jesus',
      'michael',
      'ninja',
      'mustang',
      'password1',
    ];

    final lowerPassword = password.toLowerCase();
    return commonPasswords.contains(lowerPassword);
  }
}
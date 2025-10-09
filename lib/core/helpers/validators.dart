// lib/core/helpers/validators.dart

/// Clase de utilidad para validaciones comunes en la aplicación
/// 
/// Todos los métodos retornan:
/// - `null` si la validación es exitosa
/// - `String` con mensaje de error si falla
/// 
/// Esto es compatible con el formato de `FormField.validator`
class Validators {
  // Constructor privado para prevenir instanciación
  Validators._();

  // ==========================================================================
  // EMAIL VALIDATION
  // ==========================================================================

  /// Regex para validación de email (RFC 5322 simplificado)
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Valida formato de email
  /// 
  /// Ejemplos:
  /// ```dart
  /// validateEmail('user@example.com') // null (válido)
  /// validateEmail('invalid') // 'Email inválido'
  /// validateEmail('') // 'Por favor ingresa tu email'
  /// validateEmail(null) // 'Por favor ingresa tu email'
  /// ```
  static String? validateEmail(String? value, {String? customEmptyMessage}) {
    if (value == null || value.trim().isEmpty) {
      return customEmptyMessage ?? 'Por favor ingresa tu email';
    }

    final trimmed = value.trim();

    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Email inválido';
    }

    // Validaciones adicionales
    if (trimmed.length > 320) {
      return 'Email demasiado largo';
    }

    // Verificar que no tenga espacios internos
    if (trimmed.contains(' ')) {
      return 'El email no puede contener espacios';
    }

    return null;
  }

  /// Valida que el email no esté en uso (requiere llamada async)
  /// Nota: Esto normalmente se haría en el backend
  static Future<String?> validateEmailNotInUse(
    String? value,
    Future<bool> Function(String) checkExists,
  ) async {
    final emailError = validateEmail(value);
    if (emailError != null) return emailError;

    final exists = await checkExists(value!.trim());
    if (exists) {
      return 'Este email ya está registrado';
    }

    return null;
  }

  // ==========================================================================
  // PASSWORD VALIDATION
  // ==========================================================================

  /// Requisitos mínimos de contraseña
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 128;

  /// Valida contraseña con requisitos básicos
  /// 
  /// Requisitos:
  /// - Mínimo 6 caracteres (configurable)
  /// - Máximo 128 caracteres
  /// 
  /// Ejemplos:
  /// ```dart
  /// validatePassword('abc123') // null (válido)
  /// validatePassword('abc') // 'La contraseña debe tener al menos 6 caracteres'
  /// validatePassword('') // 'Por favor ingresa una contraseña'
  /// ```
  static String? validatePassword(
    String? value, {
    int minLength = minPasswordLength,
    String? customEmptyMessage,
  }) {
    if (value == null || value.isEmpty) {
      return customEmptyMessage ?? 'Por favor ingresa una contraseña';
    }

    if (value.length < minLength) {
      return 'La contraseña debe tener al menos $minLength caracteres';
    }

    if (value.length > maxPasswordLength) {
      return 'La contraseña es demasiado larga (máximo $maxPasswordLength caracteres)';
    }

    return null;
  }

  /// Valida contraseña con requisitos estrictos (para producción)
  /// 
  /// Requisitos:
  /// - Mínimo 8 caracteres
  /// - Al menos una letra mayúscula
  /// - Al menos una letra minúscula
  /// - Al menos un número
  /// - Opcionalmente, un carácter especial
  static String? validateStrongPassword(
    String? value, {
    bool requireSpecialChar = false,
  }) {
    if (value == null || value.isEmpty) {
      return 'Por favor ingresa una contraseña';
    }

    if (value.length < 8) {
      return 'La contraseña debe tener al menos 8 caracteres';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'La contraseña debe contener al menos una letra mayúscula';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'La contraseña debe contener al menos una letra minúscula';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'La contraseña debe contener al menos un número';
    }

    if (requireSpecialChar && !RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'La contraseña debe contener al menos un carácter especial';
    }

    return null;
  }

  /// Valida que dos contraseñas coincidan
  static String? validatePasswordConfirmation(
    String? value,
    String? originalPassword,
  ) {
    if (value == null || value.isEmpty) {
      return 'Por favor confirma tu contraseña';
    }

    if (value != originalPassword) {
      return 'Las contraseñas no coinciden';
    }

    return null;
  }

  /// Calcula la fortaleza de una contraseña (0-100)
  static PasswordStrength calculatePasswordStrength(String password) {
    if (password.isEmpty) {
      return PasswordStrength(score: 0, label: 'Sin contraseña');
    }

    int score = 0;

    // Longitud
    if (password.length >= 8) score += 20;
    if (password.length >= 12) score += 10;
    if (password.length >= 16) score += 10;

    // Complejidad
    if (RegExp(r'[a-z]').hasMatch(password)) score += 15;
    if (RegExp(r'[A-Z]').hasMatch(password)) score += 15;
    if (RegExp(r'[0-9]').hasMatch(password)) score += 15;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) score += 15;

    // Penalización por patrones comunes
    if (RegExp(r'(.)\1{2,}').hasMatch(password)) score -= 10; // caracteres repetidos
    if (RegExp(r'(012|123|234|345|456|567|678|789|890)').hasMatch(password)) {
      score -= 10; // secuencias numéricas
    }

    score = score.clamp(0, 100);

    String label;
    if (score < 30) {
      label = 'Muy débil';
    } else if (score < 50) {
      label = 'Débil';
    } else if (score < 70) {
      label = 'Media';
    } else if (score < 90) {
      label = 'Fuerte';
    } else {
      label = 'Muy fuerte';
    }

    return PasswordStrength(score: score, label: label);
  }

  // ==========================================================================
  // NAME VALIDATION
  // ==========================================================================

  /// Valida nombre (first name o full name)
  /// 
  /// Requisitos:
  /// - Mínimo 2 caracteres
  /// - Máximo 50 caracteres
  /// - Solo letras y espacios (permite acentos)
  static String? validateName(
    String? value, {
    int minLength = 2,
    int maxLength = 50,
    String fieldName = 'nombre',
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Por favor ingresa tu $fieldName';
    }

    final trimmed = value.trim();

    if (trimmed.length < minLength) {
      return 'El $fieldName debe tener al menos $minLength caracteres';
    }

    if (trimmed.length > maxLength) {
      return 'El $fieldName es demasiado largo (máximo $maxLength caracteres)';
    }

    // Permitir letras (incluyendo acentos), espacios, guiones y apóstrofes
    if (!RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s'\-]+$").hasMatch(trimmed)) {
      return 'El $fieldName solo puede contener letras';
    }

    // No permitir solo espacios
    if (trimmed.replaceAll(RegExp(r'\s'), '').isEmpty) {
      return 'El $fieldName no puede estar vacío';
    }

    return null;
  }

  // ==========================================================================
  // PHONE VALIDATION
  // ==========================================================================

  /// Valida número de teléfono de EE.UU.
  /// 
  /// Formatos aceptados:
  /// - (555) 123-4567
  /// - 555-123-4567
  /// - 555.123.4567
  /// - 5551234567
  static String? validateUSPhone(String? value, {bool required = true}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Por favor ingresa un número de teléfono' : null;
    }

    // Eliminar caracteres no numéricos
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');

    // Debe tener exactamente 10 dígitos
    if (digitsOnly.length != 10) {
      return 'El número debe tener 10 dígitos';
    }

    // Validar que no empiece con 0 o 1
    if (digitsOnly.startsWith('0') || digitsOnly.startsWith('1')) {
      return 'Número de teléfono inválido';
    }

    return null;
  }

  /// Formatea un número de teléfono a formato (XXX) XXX-XXXX
  static String formatUSPhone(String phone) {
    final digitsOnly = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    if (digitsOnly.length != 10) return phone;

    return '(${digitsOnly.substring(0, 3)}) ${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6)}';
  }

  // ==========================================================================
  // ADDRESS VALIDATION
  // ==========================================================================

  /// Valida dirección (campo de texto simple)
  static String? validateAddress(String? value, {bool required = true}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Por favor ingresa una dirección' : null;
    }

    final trimmed = value.trim();

    if (trimmed.length < 5) {
      return 'La dirección es demasiado corta';
    }

    if (trimmed.length > 200) {
      return 'La dirección es demasiado larga';
    }

    return null;
  }

  /// Valida ZIP code de EE.UU. (5 dígitos)
  static String? validateZipCode(String? value, {bool required = true}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Por favor ingresa un ZIP code' : null;
    }

    final trimmed = value.trim();

    if (!RegExp(r'^\d{5}$').hasMatch(trimmed)) {
      return 'ZIP code debe tener 5 dígitos';
    }

    return null;
  }

  // ==========================================================================
  // NUMERIC VALIDATION
  // ==========================================================================

  /// Valida que sea un número
  static String? validateNumber(
    String? value, {
    bool required = true,
    num? min,
    num? max,
    String fieldName = 'campo',
  }) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Por favor ingresa un valor para $fieldName' : null;
    }

    final number = num.tryParse(value.trim());
    
    if (number == null) {
      return 'Debe ser un número válido';
    }

    if (min != null && number < min) {
      return 'El valor debe ser mayor o igual a $min';
    }

    if (max != null && number > max) {
      return 'El valor debe ser menor o igual a $max';
    }

    return null;
  }

  /// Valida que sea un número entero
  static String? validateInteger(
    String? value, {
    bool required = true,
    int? min,
    int? max,
    String fieldName = 'campo',
  }) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Por favor ingresa un valor para $fieldName' : null;
    }

    final number = int.tryParse(value.trim());
    
    if (number == null) {
      return 'Debe ser un número entero';
    }

    if (min != null && number < min) {
      return 'El valor debe ser mayor o igual a $min';
    }

    if (max != null && number > max) {
      return 'El valor debe ser menor o igual a $max';
    }

    return null;
  }

  // ==========================================================================
  // GENERAL VALIDATION
  // ==========================================================================

  /// Valida que un campo no esté vacío
  static String? validateRequired(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return fieldName != null 
        ? 'El campo $fieldName es requerido'
        : 'Este campo es requerido';
    }
    return null;
  }

  /// Valida longitud mínima
  static String? validateMinLength(
    String? value,
    int minLength, {
    String? fieldName,
  }) {
    if (value == null || value.isEmpty) {
      return null; // No validar si está vacío (usar validateRequired para eso)
    }

    if (value.length < minLength) {
      return fieldName != null
        ? '$fieldName debe tener al menos $minLength caracteres'
        : 'Debe tener al menos $minLength caracteres';
    }

    return null;
  }

  /// Valida longitud máxima
  static String? validateMaxLength(
    String? value,
    int maxLength, {
    String? fieldName,
  }) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.length > maxLength) {
      return fieldName != null
        ? '$fieldName no puede exceder $maxLength caracteres'
        : 'No puede exceder $maxLength caracteres';
    }

    return null;
  }

  /// Combina múltiples validadores
  /// 
  /// Ejemplo:
  /// ```dart
  /// validator: Validators.combine([
  ///   (value) => Validators.validateRequired(value),
  ///   (value) => Validators.validateEmail(value),
  /// ])
  /// ```
  static String? Function(String?) combine(
    List<String? Function(String?)> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}

// ============================================================================
// CLASES DE RESULTADO
// ============================================================================

/// Resultado de cálculo de fortaleza de contraseña
class PasswordStrength {
  final int score; // 0-100
  final String label; // 'Muy débil', 'Débil', 'Media', 'Fuerte', 'Muy fuerte'

  const PasswordStrength({
    required this.score,
    required this.label,
  });

  /// Retorna un color apropiado para mostrar en UI
  /// (requiere import de material.dart en el archivo que lo use)
  int get colorValue {
    if (score < 30) return 0xFFD32F2F; // Red 700
    if (score < 50) return 0xFFF57C00; // Orange 700
    if (score < 70) return 0xFFFBC02D; // Yellow 700
    if (score < 90) return 0xFF7CB342; // Light Green 600
    return 0xFF388E3C; // Green 700
  }

  @override
  String toString() => 'PasswordStrength(score: $score, label: $label)';
}

// ============================================================================
// EXTENSIONES ÚTILES
// ============================================================================

extension StringValidation on String? {
  /// Verifica si el string es un email válido
  bool get isValidEmail => Validators.validateEmail(this) == null;

  /// Verifica si el string es una contraseña válida
  bool get isValidPassword => Validators.validatePassword(this) == null;

  /// Verifica si el string es un nombre válido
  bool get isValidName => Validators.validateName(this) == null;

  /// Verifica si el string es un teléfono válido
  bool get isValidUSPhone => Validators.validateUSPhone(this) == null;

  /// Verifica si el string es un ZIP code válido
  bool get isValidZipCode => Validators.validateZipCode(this) == null;
}
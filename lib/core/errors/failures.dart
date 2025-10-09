// lib/core/errors/failures.dart

import 'package:equatable/equatable.dart';
import 'package:citizenship_app/core/errors/exceptions.dart';

/// Severidad del fallo (útil para logging y UI)
enum FailureSeverity {
  /// Error leve - el usuario puede continuar
  low,
  
  /// Error medio - alguna funcionalidad no está disponible
  medium,
  
  /// Error crítico - el usuario debe tomar acción
  high,
  
  /// Error fatal - la app no puede continuar
  critical,
}

/// Clase base para todos los fallos en la capa de dominio
/// 
/// Los Failures son objetos de valor que representan errores de forma type-safe.
/// Se usan en el patrón Either<Failure, Success> para manejo de errores funcional.
/// 
/// A diferencia de las [AppException], los Failures:
/// - Son inmutables
/// - No contienen stack traces
/// - Son más apropiados para la capa de dominio
/// - Facilitan el testing
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];

  /// Indica si este error es recuperable (el usuario puede reintentar)
  bool get isRecoverable => true;

  /// Severidad del fallo para logging y UI
  FailureSeverity get severity => FailureSeverity.medium;

  /// Convierte este Failure a un mensaje user-friendly
  String toUserMessage() => message;

  @override
  String toString() => '${runtimeType}: $message${code != null ? ' (code: $code)' : ''}';
}

// ============================================================================
// AUTH FAILURES
// ============================================================================

/// Fallos relacionados con autenticación
class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
  });

  /// Crea un AuthFailure desde un AuthException
  factory AuthFailure.fromException(AuthException exception) {
    return AuthFailure(
      message: exception.message,
      code: exception.code,
    );
  }

  // === Factory methods comunes ===

  factory AuthFailure.userNotFound() => const AuthFailure(
        message: 'Usuario no encontrado',
        code: 'user-not-found',
      );

  factory AuthFailure.wrongPassword() => const AuthFailure(
        message: 'Contraseña incorrecta',
        code: 'wrong-password',
      );

  factory AuthFailure.emailAlreadyInUse() => const AuthFailure(
        message: 'El email ya está en uso',
        code: 'email-already-in-use',
      );

  factory AuthFailure.weakPassword() => const AuthFailure(
        message: 'La contraseña es muy débil',
        code: 'weak-password',
      );

  factory AuthFailure.invalidEmail() => const AuthFailure(
        message: 'Email inválido',
        code: 'invalid-email',
      );

  factory AuthFailure.sessionExpired() => const AuthFailure(
        message: 'Tu sesión ha expirado',
        code: 'session-expired',
      );

  factory AuthFailure.profileCreationTimeout() => const AuthFailure(
        message: 'El perfil está tardando en crearse',
        code: 'profile-creation-timeout',
      );

  @override
  FailureSeverity get severity {
    switch (code) {
      case 'session-expired':
      case 'user-disabled':
        return FailureSeverity.high;
      case 'profile-creation-timeout':
        return FailureSeverity.critical;
      default:
        return FailureSeverity.medium;
    }
  }

  @override
  bool get isRecoverable {
    // Estos errores no son recuperables sin acción externa
    return code != 'user-disabled' && code != 'email-already-in-use';
  }
}

// ============================================================================
// NETWORK FAILURES
// ============================================================================

/// Fallos relacionados con la red
class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code,
  });

  factory NetworkFailure.fromException(NetworkException exception) {
    return NetworkFailure(
      message: exception.message,
      code: exception.code,
    );
  }

  factory NetworkFailure.noConnection() => const NetworkFailure(
        message: 'No hay conexión a Internet',
        code: 'no-connection',
      );

  factory NetworkFailure.timeout() => const NetworkFailure(
        message: 'La solicitud tardó demasiado',
        code: 'timeout',
      );

  factory NetworkFailure.serverError() => const NetworkFailure(
        message: 'Error del servidor',
        code: 'server-error',
      );

  @override
  FailureSeverity get severity {
    switch (code) {
      case 'no-connection':
        return FailureSeverity.high;
      case 'timeout':
        return FailureSeverity.medium;
      case 'server-error':
        return FailureSeverity.critical;
      default:
        return FailureSeverity.medium;
    }
  }

  @override
  bool get isRecoverable => true; // Siempre se puede reintentar
}

// ============================================================================
// DATA FAILURES
// ============================================================================

/// Fallos relacionados con datos
class DataFailure extends Failure {
  const DataFailure({
    required super.message,
    super.code,
  });

  factory DataFailure.fromException(DataException exception) {
    return DataFailure(
      message: exception.message,
      code: exception.code,
    );
  }

  factory DataFailure.invalidData() => const DataFailure(
        message: 'Los datos no son válidos',
        code: 'invalid-data',
      );

  factory DataFailure.notFound() => const DataFailure(
        message: 'Datos no encontrados',
        code: 'not-found',
      );

  factory DataFailure.parsingError() => const DataFailure(
        message: 'Error al procesar los datos',
        code: 'parsing-error',
      );

  @override
  FailureSeverity get severity {
    switch (code) {
      case 'not-found':
        return FailureSeverity.medium;
      case 'parsing-error':
        return FailureSeverity.high;
      default:
        return FailureSeverity.medium;
    }
  }

  @override
  bool get isRecoverable => code != 'parsing-error';
}

// ============================================================================
// CACHE FAILURES
// ============================================================================

/// Fallos relacionados con caché/almacenamiento
class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    super.code,
  });

  factory CacheFailure.fromException(CacheException exception) {
    return CacheFailure(
      message: exception.message,
      code: exception.code,
    );
  }

  factory CacheFailure.readError() => const CacheFailure(
        message: 'Error al leer del caché',
        code: 'cache-read-error',
      );

  factory CacheFailure.writeError() => const CacheFailure(
        message: 'Error al escribir en el caché',
        code: 'cache-write-error',
      );

  factory CacheFailure.notFound() => const CacheFailure(
        message: 'Dato no encontrado en caché',
        code: 'cache-not-found',
      );

  factory CacheFailure.expired() => const CacheFailure(
        message: 'Dato expirado en caché',
        code: 'cache-expired',
      );

  @override
  FailureSeverity get severity => FailureSeverity.low;

  @override
  bool get isRecoverable => true;
}

// ============================================================================
// FIRESTORE FAILURES
// ============================================================================

/// Fallos específicos de Firestore
class FirestoreFailure extends Failure {
  const FirestoreFailure({
    required super.message,
    super.code,
  });

  factory FirestoreFailure.fromException(FirestoreException exception) {
    return FirestoreFailure(
      message: exception.message,
      code: exception.code,
    );
  }

  factory FirestoreFailure.permissionDenied() => const FirestoreFailure(
        message: 'No tienes permiso para esta operación',
        code: 'permission-denied',
      );

  factory FirestoreFailure.notFound() => const FirestoreFailure(
        message: 'Documento no encontrado',
        code: 'not-found',
      );

  factory FirestoreFailure.unavailable() => const FirestoreFailure(
        message: 'Servicio no disponible temporalmente',
        code: 'unavailable',
      );

  @override
  FailureSeverity get severity {
    switch (code) {
      case 'permission-denied':
        return FailureSeverity.high;
      case 'unavailable':
        return FailureSeverity.critical;
      default:
        return FailureSeverity.medium;
    }
  }

  @override
  bool get isRecoverable => code != 'permission-denied';
}

// ============================================================================
// PLACES FAILURES
// ============================================================================

/// Fallos relacionados con Google Places API
class PlacesFailure extends Failure {
  const PlacesFailure({
    required super.message,
    super.code,
  });

  factory PlacesFailure.fromException(PlacesException exception) {
    return PlacesFailure(
      message: exception.message,
      code: exception.code,
    );
  }

  factory PlacesFailure.invalidApiKey() => const PlacesFailure(
        message: 'Error de configuración de Places API',
        code: 'invalid-api-key',
      );

  factory PlacesFailure.quotaExceeded() => const PlacesFailure(
        message: 'Límite de búsquedas alcanzado',
        code: 'quota-exceeded',
      );

  factory PlacesFailure.noResults() => const PlacesFailure(
        message: 'No se encontraron direcciones',
        code: 'no-results',
      );

  @override
  FailureSeverity get severity {
    switch (code) {
      case 'invalid-api-key':
        return FailureSeverity.critical;
      case 'quota-exceeded':
        return FailureSeverity.high;
      default:
        return FailureSeverity.medium;
    }
  }

  @override
  bool get isRecoverable => code != 'invalid-api-key';
}

// ============================================================================
// SUBSCRIPTION FAILURES
// ============================================================================

/// Fallos relacionados con suscripciones y pagos
class SubscriptionFailure extends Failure {
  const SubscriptionFailure({
    required super.message,
    super.code,
  });

  factory SubscriptionFailure.fromException(SubscriptionException exception) {
    return SubscriptionFailure(
      message: exception.message,
      code: exception.code,
    );
  }

  factory SubscriptionFailure.storeNotAvailable() => const SubscriptionFailure(
        message: 'La tienda no está disponible',
        code: 'store-not-available',
      );

  factory SubscriptionFailure.purchaseFailed() => const SubscriptionFailure(
        message: 'La compra falló',
        code: 'purchase-failed',
      );

  factory SubscriptionFailure.purchaseCancelled() => const SubscriptionFailure(
        message: 'Compra cancelada',
        code: 'purchase-cancelled',
      );

  factory SubscriptionFailure.verificationFailed() => const SubscriptionFailure(
        message: 'No se pudo verificar la compra',
        code: 'verification-failed',
      );

  @override
  FailureSeverity get severity {
    switch (code) {
      case 'purchase-cancelled':
        return FailureSeverity.low;
      case 'verification-failed':
        return FailureSeverity.high;
      default:
        return FailureSeverity.medium;
    }
  }

  @override
  bool get isRecoverable => code != 'verification-failed';
}

// ============================================================================
// VALIDATION FAILURES
// ============================================================================

/// Fallos de validación
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors;

  const ValidationFailure({
    required super.message,
    super.code,
    this.fieldErrors,
  });

  factory ValidationFailure.fromException(ValidationException exception) {
    return ValidationFailure(
      message: exception.message,
      code: exception.code,
      fieldErrors: exception.fieldErrors,
    );
  }

  factory ValidationFailure.invalidEmail() => const ValidationFailure(
        message: 'Email inválido',
        code: 'invalid-email',
      );

  factory ValidationFailure.weakPassword() => const ValidationFailure(
        message: 'Contraseña muy débil',
        code: 'weak-password',
      );

  factory ValidationFailure.requiredField(String fieldName) => ValidationFailure(
        message: 'El campo "$fieldName" es requerido',
        code: 'required-field',
      );

  factory ValidationFailure.multipleErrors(Map<String, String> errors) => ValidationFailure(
        message: 'Hay errores en el formulario',
        code: 'multiple-errors',
        fieldErrors: errors,
      );

  @override
  FailureSeverity get severity => FailureSeverity.low;

  @override
  bool get isRecoverable => true;

  @override
  List<Object?> get props => [message, code, fieldErrors];
}

// ============================================================================
// PERMISSION FAILURES
// ============================================================================

/// Fallos relacionados con permisos
class PermissionFailure extends Failure {
  const PermissionFailure({
    required super.message,
    super.code,
  });

  factory PermissionFailure.fromException(PermissionException exception) {
    return PermissionFailure(
      message: exception.message,
      code: exception.code,
    );
  }

  factory PermissionFailure.denied(String permission) => PermissionFailure(
        message: 'Permiso de $permission denegado',
        code: 'permission-denied',
      );

  factory PermissionFailure.permanentlyDenied(String permission) => PermissionFailure(
        message: 'Permiso de $permission denegado permanentemente',
        code: 'permission-permanently-denied',
      );

  @override
  FailureSeverity get severity {
    return code == 'permission-permanently-denied'
        ? FailureSeverity.high
        : FailureSeverity.medium;
  }

  @override
  bool get isRecoverable => code != 'permission-permanently-denied';
}

// ============================================================================
// SERVER FAILURES
// ============================================================================

/// Fallo genérico del servidor
class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.code,
  });

  factory ServerFailure.generic() => const ServerFailure(
        message: 'Error del servidor',
        code: 'server-error',
      );

  factory ServerFailure.maintenance() => const ServerFailure(
        message: 'El servidor está en mantenimiento',
        code: 'maintenance',
      );

  @override
  FailureSeverity get severity => FailureSeverity.critical;

  @override
  bool get isRecoverable => code != 'maintenance';
}

// ============================================================================
// UNEXPECTED FAILURES
// ============================================================================

/// Fallo inesperado/desconocido
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'Ha ocurrido un error inesperado',
    super.code,
  });

  @override
  FailureSeverity get severity => FailureSeverity.critical;

  @override
  bool get isRecoverable => true;
}

// ============================================================================
// HELPER EXTENSIONS
// ============================================================================

/// Extension helper para convertir Exceptions a Failures fácilmente
extension ExceptionToFailure on AppException {
  Failure toFailure() {
    if (this is AuthException) {
      return AuthFailure.fromException(this as AuthException);
    } else if (this is NetworkException) {
      return NetworkFailure.fromException(this as NetworkException);
    } else if (this is DataException) {
      return DataFailure.fromException(this as DataException);
    } else if (this is CacheException) {
      return CacheFailure.fromException(this as CacheException);
    } else if (this is FirestoreException) {
      return FirestoreFailure.fromException(this as FirestoreException);
    } else if (this is PlacesException) {
      return PlacesFailure.fromException(this as PlacesException);
    } else if (this is SubscriptionException) {
      return SubscriptionFailure.fromException(this as SubscriptionException);
    } else if (this is ValidationException) {
      return ValidationFailure.fromException(this as ValidationException);
    } else if (this is PermissionException) {
      return PermissionFailure.fromException(this as PermissionException);
    } else {
      return UnexpectedFailure(message: message, code: code);
    }
  }
}
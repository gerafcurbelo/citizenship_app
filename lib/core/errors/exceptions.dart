// lib/core/errors/exceptions.dart

/// Clase base para todas las excepciones de la aplicación
/// 
/// Las excepciones son errores que ocurren en la capa de datos/infraestructura
/// y deben ser convertidas a [Failure] en los repositorios.
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() {
    final buffer = StringBuffer('${runtimeType}: $message');
    if (code != null) buffer.write(' (code: $code)');
    if (originalError != null) buffer.write('\nOriginal error: $originalError');
    return buffer.toString();
  }

  /// Convierte esta excepción a un mensaje user-friendly
  String toUserMessage() => message;
}

// ============================================================================
// AUTH EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con autenticación
class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  // === Factory methods para errores comunes de Firebase Auth ===
  
  factory AuthException.userNotFound() => const AuthException(
        message: 'No se encontró un usuario con ese correo electrónico',
        code: 'user-not-found',
      );

  factory AuthException.wrongPassword() => const AuthException(
        message: 'Contraseña incorrecta',
        code: 'wrong-password',
      );

  factory AuthException.emailAlreadyInUse() => const AuthException(
        message: 'Ya existe una cuenta con este correo electrónico',
        code: 'email-already-in-use',
      );

  factory AuthException.weakPassword() => const AuthException(
        message: 'La contraseña es demasiado débil. Usa al menos 6 caracteres',
        code: 'weak-password',
      );

  factory AuthException.invalidEmail() => const AuthException(
        message: 'El correo electrónico no es válido',
        code: 'invalid-email',
      );

  factory AuthException.userDisabled() => const AuthException(
        message: 'Esta cuenta ha sido deshabilitada',
        code: 'user-disabled',
      );

  factory AuthException.operationNotAllowed() => const AuthException(
        message: 'Esta operación no está permitida',
        code: 'operation-not-allowed',
      );

  factory AuthException.tooManyRequests() => const AuthException(
        message: 'Demasiados intentos. Por favor, inténtalo más tarde',
        code: 'too-many-requests',
      );

  // === Google Sign In ===
  
  factory AuthException.googleSignInCancelled() => const AuthException(
        message: 'Inicio de sesión con Google cancelado',
        code: 'google-sign-in-cancelled',
      );

  factory AuthException.googleSignInFailed() => const AuthException(
        message: 'Error al iniciar sesión con Google',
        code: 'google-sign-in-failed',
      );

  // === Profile Management ===
  
  factory AuthException.profileNotFound() => const AuthException(
        message: 'No se encontró el perfil del usuario',
        code: 'profile-not-found',
      );

  factory AuthException.profileUpdateFailed() => const AuthException(
        message: 'Error al actualizar el perfil',
        code: 'profile-update-failed',
      );

  factory AuthException.profileCreationTimeout() => const AuthException(
        message: 'El perfil está tardando en crearse. Por favor, intenta iniciar sesión de nuevo',
        code: 'profile-creation-timeout',
      );

  // === Session Management ===
  
  factory AuthException.sessionExpired() => const AuthException(
        message: 'Tu sesión ha expirado. Por favor, inicia sesión de nuevo',
        code: 'session-expired',
      );

  factory AuthException.invalidCredential() => const AuthException(
        message: 'Las credenciales proporcionadas no son válidas',
        code: 'invalid-credential',
      );

  // === Generic ===
  
  factory AuthException.unknown({String? details}) => AuthException(
        message: 'Error de autenticación desconocido${details != null ? ': $details' : ''}',
        code: 'unknown-auth-error',
      );
}

// ============================================================================
// NETWORK EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con la red
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory NetworkException.noConnection() => const NetworkException(
        message: 'No hay conexión a Internet. Por favor, verifica tu conexión',
        code: 'no-connection',
      );

  factory NetworkException.timeout() => const NetworkException(
        message: 'La solicitud tardó demasiado tiempo. Por favor, inténtalo de nuevo',
        code: 'timeout',
      );

  factory NetworkException.serverError({int? statusCode}) => NetworkException(
        message: 'Error del servidor${statusCode != null ? ' ($statusCode)' : ''}. Por favor, inténtalo más tarde',
        code: 'server-error',
      );

  factory NetworkException.badRequest() => const NetworkException(
        message: 'Solicitud inválida',
        code: 'bad-request',
      );

  factory NetworkException.unauthorized() => const NetworkException(
        message: 'No autorizado. Por favor, inicia sesión de nuevo',
        code: 'unauthorized',
      );

  factory NetworkException.forbidden() => const NetworkException(
        message: 'No tienes permiso para acceder a este recurso',
        code: 'forbidden',
      );

  factory NetworkException.notFound() => const NetworkException(
        message: 'Recurso no encontrado',
        code: 'not-found',
      );

  factory NetworkException.tooManyRequests() => const NetworkException(
        message: 'Demasiadas solicitudes. Por favor, espera un momento',
        code: 'too-many-requests',
      );
}

// ============================================================================
// DATA EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con datos/validación
class DataException extends AppException {
  const DataException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory DataException.invalidData({String? field}) => DataException(
        message: 'Los datos${field != null ? ' del campo "$field"' : ''} no son válidos',
        code: 'invalid-data',
      );

  factory DataException.notFound({String? resource}) => DataException(
        message: 'No se encontró${resource != null ? ' $resource' : ' el recurso solicitado'}',
        code: 'not-found',
      );

  factory DataException.parsingError({String? details}) => DataException(
        message: 'Error al procesar los datos${details != null ? ': $details' : ''}',
        code: 'parsing-error',
      );

  factory DataException.serializationError() => const DataException(
        message: 'Error al serializar los datos',
        code: 'serialization-error',
      );

  factory DataException.deserializationError() => const DataException(
        message: 'Error al deserializar los datos',
        code: 'deserialization-error',
      );

  factory DataException.duplicateEntry() => const DataException(
        message: 'Ya existe una entrada con estos datos',
        code: 'duplicate-entry',
      );

  factory DataException.requiredFieldMissing(String fieldName) => DataException(
        message: 'El campo "$fieldName" es requerido',
        code: 'required-field-missing',
      );
}

// ============================================================================
// CONFIGURATION EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con configuración
class ConfigurationException extends AppException {
  const ConfigurationException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ConfigurationException.missingKey(String keyName) => ConfigurationException(
        message: 'Falta la clave de configuración: $keyName',
        code: 'missing-config-key',
      );

  factory ConfigurationException.invalidConfiguration({String? details}) => ConfigurationException(
        message: 'La configuración no es válida${details != null ? ': $details' : ''}',
        code: 'invalid-configuration',
      );

  factory ConfigurationException.missingEnvironmentFile() => const ConfigurationException(
        message: 'No se encontró el archivo .env de configuración',
        code: 'missing-env-file',
      );

  factory ConfigurationException.invalidApiKey(String service) => ConfigurationException(
        message: 'La API key de $service no es válida',
        code: 'invalid-api-key',
      );
}

// ============================================================================
// CACHE EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con el caché/almacenamiento local
class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory CacheException.readError({String? key}) => CacheException(
        message: 'Error al leer del caché${key != null ? ' (key: $key)' : ''}',
        code: 'cache-read-error',
      );

  factory CacheException.writeError({String? key}) => CacheException(
        message: 'Error al escribir en el caché${key != null ? ' (key: $key)' : ''}',
        code: 'cache-write-error',
      );

  factory CacheException.deleteError({String? key}) => CacheException(
        message: 'Error al eliminar del caché${key != null ? ' (key: $key)' : ''}',
        code: 'cache-delete-error',
      );

  factory CacheException.notFound({String? key}) => CacheException(
        message: 'No se encontró el dato en el caché${key != null ? ' (key: $key)' : ''}',
        code: 'cache-not-found',
      );

  factory CacheException.expired({String? key}) => CacheException(
        message: 'El dato del caché ha expirado${key != null ? ' (key: $key)' : ''}',
        code: 'cache-expired',
      );

  factory CacheException.initializationFailed() => const CacheException(
        message: 'Error al inicializar el sistema de caché',
        code: 'cache-init-failed',
      );
}

// ============================================================================
// FIRESTORE EXCEPTIONS
// ============================================================================

/// Excepciones específicas de Firestore
class FirestoreException extends AppException {
  const FirestoreException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory FirestoreException.permissionDenied() => const FirestoreException(
        message: 'No tienes permiso para realizar esta operación',
        code: 'permission-denied',
      );

  factory FirestoreException.notFound() => const FirestoreException(
        message: 'El documento no existe',
        code: 'not-found',
      );

  factory FirestoreException.alreadyExists() => const FirestoreException(
        message: 'El documento ya existe',
        code: 'already-exists',
      );

  factory FirestoreException.aborted() => const FirestoreException(
        message: 'La operación fue abortada',
        code: 'aborted',
      );

  factory FirestoreException.unavailable() => const FirestoreException(
        message: 'El servicio no está disponible temporalmente',
        code: 'unavailable',
      );
}

// ============================================================================
// PLACES API EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con Google Places API
class PlacesException extends AppException {
  const PlacesException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory PlacesException.invalidApiKey() => const PlacesException(
        message: 'La API key de Google Places no es válida',
        code: 'invalid-api-key',
      );

  factory PlacesException.quotaExceeded() => const PlacesException(
        message: 'Se ha excedido la cuota de la API',
        code: 'quota-exceeded',
      );

  factory PlacesException.requestDenied() => const PlacesException(
        message: 'La solicitud fue denegada',
        code: 'request-denied',
      );

  factory PlacesException.noResults() => const PlacesException(
        message: 'No se encontraron resultados',
        code: 'no-results',
      );

  factory PlacesException.invalidRequest() => const PlacesException(
        message: 'Solicitud inválida',
        code: 'invalid-request',
      );
}

// ============================================================================
// SUBSCRIPTION/PAYMENT EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con suscripciones y pagos
class SubscriptionException extends AppException {
  const SubscriptionException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory SubscriptionException.storeNotAvailable() => const SubscriptionException(
        message: 'La tienda no está disponible',
        code: 'store-not-available',
      );

  factory SubscriptionException.productNotFound() => const SubscriptionException(
        message: 'Producto no encontrado',
        code: 'product-not-found',
      );

  factory SubscriptionException.purchaseFailed() => const SubscriptionException(
        message: 'La compra falló. Por favor, inténtalo de nuevo',
        code: 'purchase-failed',
      );

  factory SubscriptionException.purchaseCancelled() => const SubscriptionException(
        message: 'Compra cancelada',
        code: 'purchase-cancelled',
      );

  factory SubscriptionException.verificationFailed() => const SubscriptionException(
        message: 'No se pudo verificar la compra',
        code: 'verification-failed',
      );

  factory SubscriptionException.alreadyOwned() => const SubscriptionException(
        message: 'Ya posees este producto',
        code: 'already-owned',
      );
}

// ============================================================================
// VALIDATION EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con validación de entrada
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException({
    required super.message,
    super.code,
    this.fieldErrors,
    super.originalError,
    super.stackTrace,
  });

  factory ValidationException.invalidEmail() => const ValidationException(
        message: 'El correo electrónico no es válido',
        code: 'invalid-email',
      );

  factory ValidationException.weakPassword() => const ValidationException(
        message: 'La contraseña debe tener al menos 6 caracteres',
        code: 'weak-password',
      );

  factory ValidationException.passwordMismatch() => const ValidationException(
        message: 'Las contraseñas no coinciden',
        code: 'password-mismatch',
      );

  factory ValidationException.requiredField(String fieldName) => ValidationException(
        message: 'El campo "$fieldName" es requerido',
        code: 'required-field',
      );

  factory ValidationException.invalidFormat(String fieldName) => ValidationException(
        message: 'El formato del campo "$fieldName" no es válido',
        code: 'invalid-format',
      );

  factory ValidationException.multipleErrors(Map<String, String> errors) => ValidationException(
        message: 'Hay errores en el formulario',
        code: 'multiple-errors',
        fieldErrors: errors,
      );

  @override
  String toString() {
    final buffer = StringBuffer(super.toString());
    if (fieldErrors != null && fieldErrors!.isNotEmpty) {
      buffer.write('\nField errors:');
      fieldErrors!.forEach((field, error) {
        buffer.write('\n  - $field: $error');
      });
    }
    return buffer.toString();
  }
}

// ============================================================================
// PERMISSION EXCEPTIONS
// ============================================================================

/// Excepciones relacionadas con permisos del dispositivo
class PermissionException extends AppException {
  const PermissionException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory PermissionException.denied(String permission) => PermissionException(
        message: 'Permiso de $permission denegado',
        code: 'permission-denied',
      );

  factory PermissionException.permanentlyDenied(String permission) => PermissionException(
        message: 'Permiso de $permission denegado permanentemente. Por favor, habilítalo en configuración',
        code: 'permission-permanently-denied',
      );

  factory PermissionException.restricted(String permission) => PermissionException(
        message: 'Permiso de $permission restringido',
        code: 'permission-restricted',
      );
}
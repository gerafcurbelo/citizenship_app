// lib/core/errors/exceptions.dart

/// Clase base para todas las excepciones de la aplicación
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  AppException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => 'AppException: $message (code: $code)';
}

/// Excepciones relacionadas con autenticación
class AuthException extends AppException {
  AuthException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory AuthException.userNotFound() => AuthException(
        message: 'No se encontró un usuario con ese correo electrónico',
        code: 'user-not-found',
      );

  factory AuthException.wrongPassword() => AuthException(
        message: 'Contraseña incorrecta',
        code: 'wrong-password',
      );

  factory AuthException.emailAlreadyInUse() => AuthException(
        message: 'Ya existe una cuenta con este correo electrónico',
        code: 'email-already-in-use',
      );

  factory AuthException.weakPassword() => AuthException(
        message: 'La contraseña es demasiado débil',
        code: 'weak-password',
      );

  factory AuthException.invalidEmail() => AuthException(
        message: 'El correo electrónico no es válido',
        code: 'invalid-email',
      );

  factory AuthException.userDisabled() => AuthException(
        message: 'Esta cuenta ha sido deshabilitada',
        code: 'user-disabled',
      );

  factory AuthException.operationNotAllowed() => AuthException(
        message: 'Esta operación no está permitida',
        code: 'operation-not-allowed',
      );

  factory AuthException.tooManyRequests() => AuthException(
        message: 'Demasiados intentos. Por favor, inténtalo más tarde',
        code: 'too-many-requests',
      );

  factory AuthException.googleSignInCancelled() => AuthException(
        message: 'Inicio de sesión con Google cancelado',
        code: 'google-sign-in-cancelled',
      );

  factory AuthException.googleSignInFailed() => AuthException(
        message: 'Error al iniciar sesión con Google',
        code: 'google-sign-in-failed',
      );

  factory AuthException.profileNotFound() => AuthException(
        message: 'No se encontró el perfil del usuario',
        code: 'profile-not-found',
      );

  factory AuthException.profileUpdateFailed() => AuthException(
        message: 'Error al actualizar el perfil',
        code: 'profile-update-failed',
      );

  factory AuthException.unknown({String? details}) => AuthException(
        message: 'Error de autenticación desconocido${details != null ? ': $details' : ''}',
        code: 'unknown-auth-error',
      );
}

/// Excepciones relacionadas con la red
class NetworkException extends AppException {
  NetworkException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory NetworkException.noConnection() => NetworkException(
        message: 'No hay conexión a Internet',
        code: 'no-connection',
      );

  factory NetworkException.timeout() => NetworkException(
        message: 'La solicitud tardó demasiado tiempo',
        code: 'timeout',
      );

  factory NetworkException.serverError() => NetworkException(
        message: 'Error del servidor. Por favor, inténtalo más tarde',
        code: 'server-error',
      );
}

/// Excepciones relacionadas con datos/validación
class DataException extends AppException {
  DataException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory DataException.invalidData() => DataException(
        message: 'Los datos recibidos no son válidos',
        code: 'invalid-data',
      );

  factory DataException.notFound() => DataException(
        message: 'No se encontraron los datos solicitados',
        code: 'not-found',
      );

  factory DataException.parsingError() => DataException(
        message: 'Error al procesar los datos',
        code: 'parsing-error',
      );
}

/// Excepciones relacionadas con configuración
class ConfigurationException extends AppException {
  ConfigurationException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ConfigurationException.missingKey(String keyName) => ConfigurationException(
        message: 'Falta la clave de configuración: $keyName',
        code: 'missing-config-key',
      );

  factory ConfigurationException.invalidConfiguration() => ConfigurationException(
        message: 'La configuración no es válida',
        code: 'invalid-configuration',
      );
}

/// Excepciones relacionadas con el caché/almacenamiento local
class CacheException extends AppException {
  CacheException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory CacheException.readError() => CacheException(
        message: 'Error al leer del caché',
        code: 'cache-read-error',
      );

  factory CacheException.writeError() => CacheException(
        message: 'Error al escribir en el caché',
        code: 'cache-write-error',
      );
}
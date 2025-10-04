// lib/core/errors/failures.dart

import 'package:equatable/equatable.dart';

/// Clase base para todos los fallos en la capa de dominio
/// Los Failures son objetos de valor que representan errores de forma type-safe
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

/// Fallos relacionados con autenticación
class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
  });

  @override
  String toString() => 'AuthFailure: $message';
}

/// Fallos relacionados con la red
class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code,
  });

  @override
  String toString() => 'NetworkFailure: $message';
}

/// Fallos relacionados con datos
class DataFailure extends Failure {
  const DataFailure({
    required super.message,
    super.code,
  });

  @override
  String toString() => 'DataFailure: $message';
}

/// Fallos relacionados con caché/almacenamiento
class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    super.code,
  });

  @override
  String toString() => 'CacheFailure: $message';
}

/// Fallos relacionados con permisos
class PermissionFailure extends Failure {
  const PermissionFailure({
    required super.message,
    super.code,
  });

  @override
  String toString() => 'PermissionFailure: $message';
}

/// Fallo genérico del servidor
class ServerFailure extends Failure {
  const ServerFailure({
    required super.message,
    super.code,
  });

  @override
  String toString() => 'ServerFailure: $message';
}

/// Fallo de validación
class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code,
  });

  @override
  String toString() => 'ValidationFailure: $message';
}

/// Fallo inesperado/desconocido
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'Ha ocurrido un error inesperado',
    super.code,
  });

  @override
  String toString() => 'UnexpectedFailure: $message';
}
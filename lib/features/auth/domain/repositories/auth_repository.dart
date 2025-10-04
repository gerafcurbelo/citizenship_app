// lib/features/auth/domain/repositories/auth_repository.dart

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:citizenship_app/features/auth/domain/entities/user_entity.dart';
import 'package:citizenship_app/core/errors/failures.dart';

/// Repositorio de autenticación
/// Define el contrato para todas las operaciones de autenticación
abstract class AuthRepository {
  /// Stream que emite cambios en el estado de autenticación del usuario
  /// Retorna null cuando no hay usuario autenticado
  Stream<auth.User?> get user;

  /// Obtiene el perfil completo del usuario desde Firestore
  /// 
  /// [uid] El ID del usuario de Firebase Auth
  /// 
  /// Returns [Right(UserEntity)] si el perfil existe
  /// Returns [Left(AuthFailure)] si hay algún error
  Future<Either<AuthFailure, UserEntity>> getUserProfile(String uid);

  /// Inicia sesión con Google
  /// 
  /// Returns [Right(void)] si el inicio de sesión es exitoso
  /// Returns [Left(AuthFailure)] si hay algún error o el usuario cancela
  Future<Either<AuthFailure, void>> signInWithGoogle();

  /// Registra un nuevo usuario con email y contraseña
  /// 
  /// [email] Correo electrónico del usuario
  /// [password] Contraseña del usuario
  /// 
  /// Returns [Right(void)] si el registro es exitoso
  /// Returns [Left(AuthFailure)] si hay algún error
  Future<Either<AuthFailure, void>> signUp({
    required String email,
    required String password,
    required String firstName, // 🆕 NUEVO
    required String fullAddress, // 🆕 NUEVO
  });

  /// Inicia sesión con email y contraseña
  /// 
  /// [email] Correo electrónico del usuario
  /// [password] Contraseña del usuario
  /// 
  /// Returns [Right(void)] si el inicio de sesión es exitoso
  /// Returns [Left(AuthFailure)] si hay algún error
  Future<Either<AuthFailure, void>> signIn({
    required String email,
    required String password,
  });

  /// Cierra la sesión del usuario actual
  /// 
  /// Returns [Right(void)] si el cierre de sesión es exitoso
  /// Returns [Left(AuthFailure)] si hay algún error
  Future<Either<AuthFailure, void>> signOut();

  /// Actualiza el progreso de estudio del usuario
  /// 
  /// [userId] ID del usuario
  /// [topic] Nombre del tema/tópico
  /// [newIndex] Nuevo índice de progreso
  /// [isCompleted] Si el tema está completado
  /// 
  /// Returns [Right(void)] si la actualización es exitosa
  /// Returns [Left(AuthFailure)] si hay algún error
  Future<Either<AuthFailure, void>> updateUserProgress({
    required String userId,
    required String topic,
    required int newIndex,
    bool isCompleted = false,
  });

  /// Actualiza los datos de ubicación del usuario
  /// 
  /// [userId] ID del usuario
  /// [zipCode] Código postal
  /// [officials] Mapa con información de representantes locales
  /// 
  /// Returns [Right(void)] si la actualización es exitosa
  /// Returns [Left(AuthFailure)] si hay algún error
  Future<Either<AuthFailure, void>> updateUserLocationData(
    String userId,
    String zipCode,
    Map<String, String> localOfficials,
  );
}
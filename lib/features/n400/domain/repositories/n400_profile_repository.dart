// lib/features/n400/domain/repositories/n400_profile_repository.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_profile_entity.dart';
import 'package:citizenship_app/core/errors/failures.dart';

/// Repositorio de perfiles N-400
/// Define el contrato para gestionar los perfiles de los usuarios
abstract class N400ProfileRepository {
  /// Obtiene el perfil N-400 de un usuario
  /// 
  /// [userId] ID del usuario
  /// 
  /// Returns [Right(N400ProfileEntity)] si existe el perfil
  /// Returns [Left(DataFailure)] si no existe o hay error
  Future<Either<DataFailure, N400ProfileEntity>> getN400Profile(
    String userId,
  );

  /// Guarda el perfil N-400 completo desde las respuestas del wizard
  /// 
  /// [userId] ID del usuario
  /// [wizardResponses] Mapa con las respuestas del wizard
  /// 
  /// Returns [Right(void)] si se guarda exitosamente
  /// Returns [Left(DataFailure)] si hay algún error
  Future<Either<DataFailure, void>> saveN400Profile(
    String userId,
    Map<String, dynamic> wizardResponses,
  );

  /// Actualiza campos específicos del perfil N-400
  /// 
  /// [userId] ID del usuario
  /// [updates] Mapa con los campos a actualizar
  /// 
  /// Returns [Right(void)] si se actualiza exitosamente
  /// Returns [Left(DataFailure)] si hay algún error
  Future<Either<DataFailure, void>> updateN400Profile(
    String userId,
    Map<String, dynamic> updates,
  );

  /// Verifica si el usuario ha completado el wizard
  /// 
  /// [userId] ID del usuario
  /// 
  /// Returns [Right(bool)] true si completó el wizard
  /// Returns [Left(DataFailure)] si hay algún error
  Future<Either<DataFailure, bool>> hasCompletedWizard(String userId);
}
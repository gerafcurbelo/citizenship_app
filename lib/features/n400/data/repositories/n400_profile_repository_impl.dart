// lib/features/n400/data/repositories/n400_profile_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/data/models/n400_profile_model.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_profile_entity.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_profile_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

class N400ProfileRepositoryImpl implements N400ProfileRepository {
  final FirebaseFirestore _firestore;
  final LoggerService _logger;

  N400ProfileRepositoryImpl({
    FirebaseFirestore? firestore,
    required LoggerService logger,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _logger = logger;

  /// Referencia a la colección de perfiles N-400
  CollectionReference get _profilesCollection =>
      _firestore.collection('n400_profiles');

  @override
  Future<Either<DataFailure, N400ProfileEntity>> getN400Profile(
    String userId,
  ) async {
    try {
      _logger.logInfo('Fetching N-400 profile', data: {'userId': userId});

      final doc = await _profilesCollection.doc(userId).get();

      if (!doc.exists) {
        _logger.logWarning('N-400 profile not found', data: {'userId': userId});
        return const Left(DataFailure(
          message: 'No se encontró el perfil N-400. Complete el wizard primero.',
          code: 'profile-not-found',
        ));
      }

      final profile = N400ProfileModel.fromFirestore(doc);

      _logger.logInfo('N-400 profile fetched successfully', data: {
        'userId': userId,
        'completedAt': profile.completedAt.toIso8601String(),
      });

      return Right(profile);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error fetching N-400 profile',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId, 'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al cargar el perfil N-400',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching N-400 profile',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId},
      );

      return const Left(DataFailure(
        message: 'Error inesperado al cargar el perfil',
      ));
    }
  }

  @override
  Future<Either<DataFailure, void>> saveN400Profile(
    String userId,
    Map<String, dynamic> wizardResponses,
  ) async {
    try {
      _logger.logInfo('Saving N-400 profile', data: {'userId': userId});

      // Convertir respuestas del wizard a modelo
      final profile = N400ProfileModel.fromWizardResponses(wizardResponses);

      // Guardar en Firestore
      await _profilesCollection.doc(userId).set(profile.toFirestore());

      _logger.logInfo('N-400 profile saved successfully', data: {
        'userId': userId,
      });

      _logger.logEvent('n400_profile_created', parameters: {
        'userId': userId,
        'hasChildren': profile.hasChildren,
        'traveledOutsideUS': profile.traveledOutsideUS,
      });

      return const Right(null);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error saving N-400 profile',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId, 'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al guardar el perfil N-400',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error saving N-400 profile',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId},
      );

      return const Left(DataFailure(
        message: 'Error inesperado al guardar el perfil',
      ));
    }
  }

  @override
  Future<Either<DataFailure, void>> updateN400Profile(
    String userId,
    Map<String, dynamic> updates,
  ) async {
    try {
      _logger.logInfo('Updating N-400 profile', data: {'userId': userId});

      // Agregar timestamp de última actualización
      updates['lastUpdatedAt'] = Timestamp.now();

      await _profilesCollection.doc(userId).update(updates);

      _logger.logInfo('N-400 profile updated successfully', data: {
        'userId': userId,
        'fieldsUpdated': updates.keys.toList(),
      });

      _logger.logEvent('n400_profile_updated', parameters: {
        'userId': userId,
        'fieldsCount': updates.length,
      });

      return const Right(null);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error updating N-400 profile',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId, 'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al actualizar el perfil N-400',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error updating N-400 profile',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId},
      );

      return const Left(DataFailure(
        message: 'Error inesperado al actualizar el perfil',
      ));
    }
  }

  @override
  Future<Either<DataFailure, bool>> hasCompletedWizard(String userId) async {
    try {
      _logger.logInfo('Checking if wizard completed', data: {'userId': userId});

      final doc = await _profilesCollection.doc(userId).get();
      final exists = doc.exists;

      _logger.logInfo('Wizard completion check', data: {
        'userId': userId,
        'completed': exists,
      });

      return Right(exists);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error checking wizard completion',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId, 'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al verificar el wizard',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error checking wizard completion',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId},
      );

      return const Left(DataFailure(
        message: 'Error inesperado al verificar el wizard',
      ));
    }
  }
}
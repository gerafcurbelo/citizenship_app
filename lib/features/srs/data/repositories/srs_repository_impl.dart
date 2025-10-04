// lib/features/srs/data/repositories/srs_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart' as dartz;
import 'package:citizenship_app/features/srs/domain/entities/srs_data_entity.dart';
import 'package:citizenship_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:citizenship_app/features/srs/domain/services/srs_service.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

class SrsRepositoryImpl implements SrsRepository {
  final FirebaseFirestore _firestore;
  final SrsService _srsService;
  final LoggerService _logger;

  SrsRepositoryImpl({
    required FirebaseFirestore firestore,
    required SrsService srsService,
    required LoggerService logger,
  })  : _firestore = firestore,
        _srsService = srsService,
        _logger = logger;

  /// Helper para obtener la referencia a un documento de SRS
  DocumentReference _getDocRef(String userId, int questionId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('srs_data')
        .doc(questionId.toString());
  }

  @override
  Future<dartz.Either<DataFailure, SrsDataEntity>> getSrsData(
    String userId,
    int questionId,
  ) async {
    try {
      _logger.logInfo('Getting SRS data', data: {
        'userId': userId,
        'questionId': questionId,
      });

      final doc = await _getDocRef(userId, questionId).get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final srsData = SrsDataEntity(
          strength: data['strength'] ?? 0,
          nextReviewDate: (data['nextReviewDate'] as Timestamp).toDate(),
          lastReviewed: (data['lastReviewed'] as Timestamp).toDate(),
        );

        _logger.logInfo('SRS data retrieved', data: {
          'questionId': questionId,
          'strength': srsData.strength,
        });

        return dartz.Right(srsData);
      } else {
        _logger.logInfo('No SRS data found, returning initial', data: {
          'questionId': questionId,
        });
        return dartz.Right(SrsDataEntity.initial());
      }
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error getting SRS data',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'questionId': questionId,
          'code': e.code,
        },
      );
      return dartz.Left(DataFailure(
        message: 'Error al cargar datos de revisión',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error getting SRS data',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'questionId': questionId,
        },
      );
      return const dartz.Left(DataFailure(
        message: 'Error inesperado al cargar datos de revisión',
      ));
    }
  }

  @override
  Future<dartz.Either<DataFailure, void>> updateSrsData(
    String userId,
    int questionId,
    bool wasCorrect,
  ) async {
    try {
      _logger.logInfo('Updating SRS data', data: {
        'userId': userId,
        'questionId': questionId,
        'wasCorrect': wasCorrect,
      });

      // 1. Obtener datos actuales
      final currentDataResult = await getSrsData(userId, questionId);

      return await currentDataResult.fold(
        (failure) => dartz.Left(failure),
        (currentData) async {
          // 2. Calcular nuevos datos con SrsService
          final newData = _srsService.calculateNextReview(currentData, wasCorrect);

          // 3. Guardar en Firestore
          await _getDocRef(userId, questionId).set({
            'strength': newData.strength,
            'nextReviewDate': Timestamp.fromDate(newData.nextReviewDate),
            'lastReviewed': Timestamp.fromDate(newData.lastReviewed),
          });

          _logger.logInfo('SRS data updated successfully', data: {
            'questionId': questionId,
            'oldStrength': currentData.strength,
            'newStrength': newData.strength,
          });

          _logger.logEvent('srs_updated', parameters: {
            'questionId': questionId,
            'wasCorrect': wasCorrect,
            'strengthChange': newData.strength - currentData.strength,
          });

          return const dartz.Right(null);
        },
      );
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error updating SRS data',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'questionId': questionId,
          'code': e.code,
        },
      );
      return dartz.Left(DataFailure(
        message: 'Error al actualizar datos de revisión',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error updating SRS data',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'questionId': questionId,
        },
      );
      return const dartz.Left(DataFailure(
        message: 'Error inesperado al actualizar datos de revisión',
      ));
    }
  }

  @override
  Future<dartz.Either<DataFailure, void>> updateMultipleSrsData(
    String userId,
    Map<int, bool> results,
  ) async {
    try {
      _logger.logInfo('Updating multiple SRS data', data: {
        'userId': userId,
        'questionCount': results.length,
      });

      final batch = _firestore.batch();

      // Para cada pregunta, obtener su estado actual y calcular el nuevo
      for (var entry in results.entries) {
        final questionId = entry.key;
        final wasCorrect = entry.value;

        // Obtener datos actuales
        final currentDataResult = await getSrsData(userId, questionId);

        await currentDataResult.fold(
          (failure) {
            _logger.logWarning(
              'Could not get SRS data for question in batch',
              data: {'questionId': questionId},
            );
          },
          (currentData) async {
            final newData = _srsService.calculateNextReview(currentData, wasCorrect);
            final docRef = _getDocRef(userId, questionId);

            batch.set(docRef, {
              'strength': newData.strength,
              'nextReviewDate': Timestamp.fromDate(newData.nextReviewDate),
              'lastReviewed': Timestamp.fromDate(newData.lastReviewed),
            });
          },
        );
      }

      await batch.commit();

      _logger.logInfo('Multiple SRS data updated successfully', data: {
        'questionCount': results.length,
      });

      _logger.logEvent('srs_batch_updated', parameters: {
        'questionCount': results.length,
      });

      return const dartz.Right(null);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error updating multiple SRS data',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'questionCount': results.length,
          'code': e.code,
        },
      );
      return dartz.Left(DataFailure(
        message: 'Error al actualizar datos de revisión múltiples',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error updating multiple SRS data',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'questionCount': results.length,
        },
      );
      return const dartz.Left(DataFailure(
        message: 'Error inesperado al actualizar datos de revisión múltiples',
      ));
    }
  }

  @override
  Future<dartz.Either<DataFailure, List<int>>> getQuestionsForReview(
    String userId,
  ) async {
    try {
      _logger.logInfo('Getting questions for review', data: {
        'userId': userId,
      });

      final now = DateTime.now();
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('srs_data')
          .where('nextReviewDate', isLessThanOrEqualTo: Timestamp.fromDate(now))
          .get();

      final questionIds = snapshot.docs
          .map((doc) => int.tryParse(doc.id) ?? 0)
          .where((id) => id > 0)
          .toList();

      _logger.logInfo('Questions for review retrieved', data: {
        'questionCount': questionIds.length,
      });

      return dartz.Right(questionIds);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error getting questions for review',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'code': e.code,
        },
      );
      return dartz.Left(DataFailure(
        message: 'Error al cargar preguntas para revisar',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error getting questions for review',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId},
      );
      return const dartz.Left(DataFailure(
        message: 'Error inesperado al cargar preguntas para revisar',
      ));
    }
  }

  @override
  Future<dartz.Either<DataFailure, SrsStats>> getUserStats(
    String userId,
  ) async {
    try {
      _logger.logInfo('Getting user SRS stats', data: {'userId': userId});

      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('srs_data')
          .get();

      final totalQuestions = snapshot.docs.length;
      int masteredQuestions = 0;
      int questionsForToday = 0;

      final now = DateTime.now();

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final strength = data['strength'] ?? 0;
        final nextReviewDate = (data['nextReviewDate'] as Timestamp).toDate();

        if (strength >= 5) masteredQuestions++;
        if (nextReviewDate.isBefore(now) || nextReviewDate.isAtSameMomentAs(now)) {
          questionsForToday++;
        }
      }

      // TODO: Implementar cálculo de racha
      final currentStreak = 0;

      final stats = SrsStats(
        totalQuestions: totalQuestions,
        reviewedQuestions: totalQuestions,
        masteredQuestions: masteredQuestions,
        questionsForToday: questionsForToday,
        currentStreak: currentStreak,
      );

      _logger.logInfo('User SRS stats retrieved', data: {
        'totalQuestions': totalQuestions,
        'masteredQuestions': masteredQuestions,
        'questionsForToday': questionsForToday,
      });

      return dartz.Right(stats);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error getting user stats',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'code': e.code,
        },
      );
      return dartz.Left(DataFailure(
        message: 'Error al cargar estadísticas',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error getting user stats',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId},
      );
      return const dartz.Left(DataFailure(
        message: 'Error inesperado al cargar estadísticas',
      ));
    }
  }
}
// lib/features/civics_lessons/data/repositories/civics_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/civics_lessons/data/models/question_model.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/domain/repositories/civics_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

class CivicsRepositoryImpl implements CivicsRepository {
  final FirebaseFirestore _firestore;
  final LoggerService _logger;

  /// Caché en memoria de las preguntas
  List<QuestionEntity>? _cachedQuestions;

  /// Timestamp del último fetch para invalidar caché antiguo (opcional)
  DateTime? _lastFetchTime;

  /// Duración del caché (24 horas por defecto)
  final Duration cacheDuration;

  CivicsRepositoryImpl({
    FirebaseFirestore? firestore,
    required LoggerService logger,
    this.cacheDuration = const Duration(hours: 24),
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _logger = logger;

  @override
  Future<Either<DataFailure, List<QuestionEntity>>> getCivicsQuestions() async {
    // Verificar si el caché es válido
    if (_isCacheValid()) {
      _logger.logInfo('Returning civics questions from cache', data: {
        'questionCount': _cachedQuestions!.length,
      });
      return Right(_cachedQuestions!);
    }

    try {
      _logger.logInfo('Fetching civics questions from Firestore');

      final snapshot = await _firestore
          .collection('civics_questions')
          .orderBy('id')
          .get();

      if (snapshot.docs.isEmpty) {
        _logger.logWarning('No civics questions found in Firestore');
        return const Left(DataFailure(
          message: 'No se encontraron preguntas de civismo',
          code: 'no-questions-found',
        ));
      }

      final questions = snapshot.docs
          .map((doc) => QuestionModel.fromFirestore(doc))
          .toList();

      // Actualizar caché
      _cachedQuestions = questions;
      _lastFetchTime = DateTime.now();

      _logger.logInfo('Civics questions fetched successfully', data: {
        'questionCount': questions.length,
      });

      _logger.logEvent('civics_questions_loaded', parameters: {
        'count': questions.length,
      });

      return Right(questions);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error fetching civics questions',
        error: e,
        stackTrace: stackTrace,
        data: {'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al cargar las preguntas de civismo',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching civics questions',
        error: e,
        stackTrace: stackTrace,
      );

      return const Left(DataFailure(
        message: 'Error inesperado al cargar las preguntas',
      ));
    }
  }

  @override
  void clearCache() {
    _logger.logInfo('Clearing civics questions cache');
    _cachedQuestions = null;
    _lastFetchTime = null;
  }

  /// Verifica si el caché es válido
  bool _isCacheValid() {
    if (_cachedQuestions == null || _lastFetchTime == null) {
      return false;
    }

    final now = DateTime.now();
    final difference = now.difference(_lastFetchTime!);

    return difference < cacheDuration;
  }
}
// lib/features/n400/data/repositories/n400_questions_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/data/models/n400_question_model.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_questions_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

class N400QuestionsRepositoryImpl implements N400QuestionsRepository {
  final FirebaseFirestore _firestore;
  final LoggerService _logger;

  /// Caché en memoria de las preguntas
  List<N400QuestionEntity>? _cachedQuestions;
  DateTime? _lastFetchTime;
  final Duration cacheDuration;

  N400QuestionsRepositoryImpl({
    FirebaseFirestore? firestore,
    required LoggerService logger,
    this.cacheDuration = const Duration(hours: 24),
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _logger = logger;

  /// Referencia a la colección de preguntas N-400
  CollectionReference get _questionsCollection =>
      _firestore.collection('n400_questions');

  @override
  Future<Either<DataFailure, List<N400QuestionEntity>>> getAllQuestions() async {
    // Verificar caché
    if (_isCacheValid()) {
      _logger.logInfo('Returning N-400 questions from cache', data: {
        'questionCount': _cachedQuestions!.length,
      });
      return Right(_cachedQuestions!);
    }

    try {
      _logger.logInfo('Fetching N-400 questions from Firestore');

      final snapshot = await _questionsCollection.orderBy('id').get();

      if (snapshot.docs.isEmpty) {
        _logger.logWarning('No N-400 questions found in Firestore');
        return const Left(DataFailure(
          message: 'No se encontraron preguntas N-400',
          code: 'no-questions-found',
        ));
      }

      final questions = snapshot.docs
          .map((doc) => N400QuestionModel.fromFirestore(doc))
          .toList();

      // Actualizar caché
      _cachedQuestions = questions;
      _lastFetchTime = DateTime.now();

      _logger.logInfo('N-400 questions fetched successfully', data: {
        'questionCount': questions.length,
      });

      _logger.logEvent('n400_questions_loaded', parameters: {
        'count': questions.length,
      });

      return Right(questions);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error fetching N-400 questions',
        error: e,
        stackTrace: stackTrace,
        data: {'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al cargar las preguntas N-400',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching N-400 questions',
        error: e,
        stackTrace: stackTrace,
      );

      return const Left(DataFailure(
        message: 'Error inesperado al cargar las preguntas',
      ));
    }
  }

  @override
  Future<Either<DataFailure, List<N400QuestionEntity>>> getQuestionsByTheme(
    String theme,
  ) async {
    try {
      _logger.logInfo('Fetching N-400 questions by theme', data: {
        'theme': theme,
      });

      final snapshot = await _questionsCollection
          .where('theme', isEqualTo: theme)
          .orderBy('id')
          .get();

      if (snapshot.docs.isEmpty) {
        _logger.logWarning('No questions found for theme', data: {
          'theme': theme,
        });
        return const Left(DataFailure(
          message: 'No se encontraron preguntas para este tema',
          code: 'no-questions-for-theme',
        ));
      }

      final questions = snapshot.docs
          .map((doc) => N400QuestionModel.fromFirestore(doc))
          .toList();

      _logger.logInfo('Questions fetched by theme', data: {
        'theme': theme,
        'count': questions.length,
      });

      return Right(questions);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error fetching questions by theme',
        error: e,
        stackTrace: stackTrace,
        data: {'theme': theme, 'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al cargar las preguntas del tema',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching questions by theme',
        error: e,
        stackTrace: stackTrace,
        data: {'theme': theme},
      );

      return const Left(DataFailure(
        message: 'Error inesperado al cargar las preguntas',
      ));
    }
  }

  @override
  Future<Either<DataFailure, List<N400QuestionEntity>>> getQuestionsByDifficulty(
    String difficulty,
  ) async {
    try {
      _logger.logInfo('Fetching N-400 questions by difficulty', data: {
        'difficulty': difficulty,
      });

      final snapshot = await _questionsCollection
          .where('difficulty', isEqualTo: difficulty)
          .orderBy('id')
          .get();

      if (snapshot.docs.isEmpty) {
        _logger.logWarning('No questions found for difficulty', data: {
          'difficulty': difficulty,
        });
        return Right([]); // No es error, simplemente no hay preguntas
      }

      final questions = snapshot.docs
          .map((doc) => N400QuestionModel.fromFirestore(doc))
          .toList();

      _logger.logInfo('Questions fetched by difficulty', data: {
        'difficulty': difficulty,
        'count': questions.length,
      });

      return Right(questions);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error fetching questions by difficulty',
        error: e,
        stackTrace: stackTrace,
        data: {'difficulty': difficulty, 'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al cargar las preguntas por dificultad',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching questions by difficulty',
        error: e,
        stackTrace: stackTrace,
        data: {'difficulty': difficulty},
      );

        return const Left(DataFailure(
          message: 'Error inesperado al cargar las preguntas',
        ));
      }
    }
  @override
  Future<Either<DataFailure, N400QuestionEntity>> getQuestionById(
    int questionId,
  ) async {
    try {
      _logger.logInfo('Fetching N-400 question by ID', data: {
        'questionId': questionId,
      });

      final snapshot = await _questionsCollection
          .where('id', isEqualTo: questionId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        _logger.logWarning('Question not found', data: {
          'questionId': questionId,
        });
        return const Left(DataFailure(
          message: 'No se encontró la pregunta',
          code: 'question-not-found',
        ));
      }

      final question = N400QuestionModel.fromFirestore(snapshot.docs.first);

      _logger.logInfo('Question fetched successfully', data: {
        'questionId': questionId,
      });

      return Right(question);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error fetching question by ID',
        error: e,
        stackTrace: stackTrace,
        data: {'questionId': questionId, 'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al cargar la pregunta',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching question by ID',
        error: e,
        stackTrace: stackTrace,
        data: {'questionId': questionId},
      );

      return const Left(DataFailure(
        message: 'Error inesperado al cargar la pregunta',
      ));
    }
  }

  @override
  Future<Either<DataFailure, List<String>>> getAllThemes() async {
    try {
      _logger.logInfo('Fetching all N-400 themes');

      // Si tenemos caché, extraer temas de ahí
      if (_isCacheValid() && _cachedQuestions != null) {
        final themes = _cachedQuestions!
            .map((q) => q.theme)
            .toSet()
            .toList()
          ..sort();

        _logger.logInfo('Themes extracted from cache', data: {
          'themeCount': themes.length,
        });

        return Right(themes);
      }

      // Si no, hacer una consulta agregada
      final snapshot = await _questionsCollection.get();

      if (snapshot.docs.isEmpty) {
        return const Left(DataFailure(
          message: 'No se encontraron temas',
          code: 'no-themes-found',
        ));
      }

      final themes = snapshot.docs
          .map((doc) => (doc.data() as Map<String, dynamic>)['theme'] as String)
          .toSet()
          .toList()
        ..sort();

      _logger.logInfo('Themes fetched successfully', data: {
        'themeCount': themes.length,
        'themes': themes,
      });

      return Right(themes);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error fetching themes',
        error: e,
        stackTrace: stackTrace,
        data: {'code': e.code},
      );

      return Left(DataFailure(
        message: 'Error al cargar los temas',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching themes',
        error: e,
        stackTrace: stackTrace,
      );

      return const Left(DataFailure(
        message: 'Error inesperado al cargar los temas',
      ));
    }
  }

  @override
  void clearCache() {
    _logger.logInfo('Clearing N-400 questions cache');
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
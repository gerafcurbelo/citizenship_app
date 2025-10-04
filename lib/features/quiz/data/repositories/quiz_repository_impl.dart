// lib/features/quiz/data/repositories/quiz_repository_impl.dart

import 'dart:convert';
import 'dart:async';
import 'package:dartz/dartz.dart' as dartz; // 👈 Añadido alias "as dartz"
import 'package:citizenship_app/features/quiz/domain/entities/answer_feedback.dart';
import 'package:citizenship_app/features/quiz/domain/entities/evaluation.dart';
import 'package:citizenship_app/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/errors/exceptions.dart';
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

class QuizRepositoryImpl implements QuizRepository {
  final Gemini _gemini;
  final LoggerService _logger;

  /// Caché de respuestas evaluadas (evita llamadas repetidas a IA)
  final Map<String, AnswerFeedback> _cache = {};

  /// Límite máximo de entradas en caché
  static const int _maxCacheSize = 100;

  /// Timeout para llamadas a Gemini
  final Duration timeout;

  QuizRepositoryImpl({
    Gemini? gemini,
    required LoggerService logger,
    this.timeout = const Duration(seconds: 30),
  })  : _gemini = gemini ?? Gemini.instance,
        _logger = logger;

  @override
  Future<dartz.Either<Failure, AnswerFeedback>> checkWrittenAnswer({
    required String context,
    required String questionText,
    required List<String> acceptableAnswers,
    required String userAnswer,
  }) async {
    // Generar clave de caché
    final cacheKey = _generateCacheKey(questionText, userAnswer);

    // Verificar caché
    if (_cache.containsKey(cacheKey)) {
      _logger.logInfo('Returning answer evaluation from cache', data: {
        'questionText': questionText,
        'userAnswer': userAnswer,
      });
      return dartz.Right(_cache[cacheKey]!);
    }

    _logger.logInfo('Checking written answer with AI', data: {
      'context': context,
      'questionText': questionText,
      'userAnswer': userAnswer,
    });

    try {
      final prompt = _buildPrompt(
        context: context,
        questionText: questionText,
        acceptableAnswers: acceptableAnswers,
        userAnswer: userAnswer,
      );

      // Llamar a Gemini con timeout
      final response = await _gemini.text(prompt).timeout(
        timeout,
        onTimeout: () {
          throw NetworkException.timeout();
        },
      );

      final text = response?.output?.trim();

      if (text == null || text.isEmpty) {
        _logger.logError('Empty response from Gemini', data: {
          'questionText': questionText,
        });
        throw DataException.invalidData();
      }

      // Parsear respuesta
      final feedback = _parseGeminiResponse(text);

      // Guardar en caché (con límite)
      _addToCache(cacheKey, feedback);

      _logger.logInfo('Answer evaluated successfully', data: {
        'evaluation': feedback.evaluation.name,
        'questionText': questionText,
      });

      _logger.logEvent('answer_evaluated', parameters: {
        'context': context,
        'evaluation': feedback.evaluation.name,
      });

      return dartz.Right(feedback);
    } on NetworkException catch (e, stackTrace) {
      _logger.logError(
        'Network error calling Gemini',
        error: e,
        stackTrace: stackTrace,
        data: {
          'questionText': questionText,
          'userAnswer': userAnswer,
        },
      );
      return dartz.Left(NetworkFailure(
        message: e.message,
        code: e.code,
      ));
    } on DataException catch (e, stackTrace) {
      _logger.logError(
        'Data error parsing Gemini response',
        error: e,
        stackTrace: stackTrace,
        data: {
          'questionText': questionText,
        },
      );
      return dartz.Left(DataFailure(
        message: e.message,
        code: e.code,
      ));
    } on FormatException catch (e, stackTrace) {
      _logger.logError(
        'JSON parsing error from Gemini',
        error: e,
        stackTrace: stackTrace,
        data: {
          'questionText': questionText,
        },
      );
      return const dartz.Left(DataFailure(
        message: 'Error al procesar la respuesta de la IA',
        code: 'json-parse-error',
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error calling Gemini',
        error: e,
        stackTrace: stackTrace,
        data: {
          'questionText': questionText,
          'userAnswer': userAnswer,
        },
      );
      return const dartz.Left(ServerFailure(
        message: 'Error al evaluar la respuesta. Por favor, inténtalo de nuevo.',
      ));
    }
  }

  @override
  void clearCache() {
    _logger.logInfo('Clearing answer evaluation cache', data: {
      'cacheSize': _cache.length,
    });
    _cache.clear();
  }

  /// Construye el prompt para Gemini
  String _buildPrompt({
    required String context,
    required String questionText,
    required List<String> acceptableAnswers,
    required String userAnswer,
  }) {
    return '''
You are an expert evaluator for $context. Your task is to evaluate a user's answer based on a provided list of acceptable answers.

The question was: "$questionText"
The official acceptable answers are: ${acceptableAnswers.join(", ")}
The user's answer was: "$userAnswer"

Analyze the user's answer:
1. If the user's answer is fully and semantically correct, respond with an evaluation of "correct" and a simple feedback message like "Correct!".
2. If the user's answer is on the right track but incomplete or missing key details (e.g., they said "the rights" for "the basic rights of Americans"), respond with an evaluation of "partiallyCorrect" and provide feedback that encourages them to be more specific, like "You're on the right track, but can you be more specific?".
3. If the user's answer is completely wrong, respond with an evaluation of "incorrect" and provide one of the correct answers as feedback.

Respond ONLY with a valid JSON object in the format:
{"evaluation": "correct|partiallyCorrect|incorrect", "feedback": "your message"}
''';
  }

  /// Parsea la respuesta de Gemini
  AnswerFeedback _parseGeminiResponse(String text) {
    // Limpiar markdown si existe
    String cleanText = text;
    if (cleanText.startsWith('```json')) {
      cleanText = cleanText.substring(7);
    }
    if (cleanText.endsWith('```')) {
      cleanText = cleanText.substring(0, cleanText.length - 3);
    }
    cleanText = cleanText.trim();

    // Parsear JSON
    final jsonResponse = jsonDecode(cleanText) as Map<String, dynamic>;

    // Obtener evaluación
    final evaluationStr = jsonResponse['evaluation'] as String?;
    final Evaluation evaluation;

    switch (evaluationStr?.toLowerCase()) {
      case 'correct':
        evaluation = Evaluation.correct;
        break;
      case 'partiallycorrect':
      case 'partially_correct':
        evaluation = Evaluation.partiallyCorrect;
        break;
      case 'incorrect':
        evaluation = Evaluation.incorrect;
        break;
      default:
        throw DataException(
          message: 'Invalid evaluation value: $evaluationStr',
          code: 'invalid-evaluation',
        );
    }

    final feedback = jsonResponse['feedback'] as String?;
    if (feedback == null || feedback.isEmpty) {
      throw DataException(
        message: 'Missing feedback in response',
        code: 'missing-feedback',
      );
    }

    return AnswerFeedback(
      evaluation: evaluation,
      feedback: feedback,
    );
  }

  /// Genera clave de caché normalizada
  String _generateCacheKey(String questionText, String userAnswer) {
    return '${questionText.toLowerCase()}-${userAnswer.toLowerCase().trim()}';
  }

  /// Añade entrada al caché con límite
  void _addToCache(String key, AnswerFeedback feedback) {
    // Si el caché está lleno, eliminar la entrada más antigua (FIFO)
    if (_cache.length >= _maxCacheSize) {
      final firstKey = _cache.keys.first;
      _cache.remove(firstKey);
      _logger.logInfo('Cache limit reached, removing oldest entry');
    }

    _cache[key] = feedback;
  }
}
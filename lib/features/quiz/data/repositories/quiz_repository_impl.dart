// lib/features/quiz/data/repositories/quiz_repository_impl.dart

import 'dart:convert';
import 'dart:async';
import 'package:dartz/dartz.dart' as dartz;
import 'package:citizenship_app/features/quiz/domain/entities/answer_feedback.dart';
import 'package:citizenship_app/features/quiz/domain/entities/evaluation.dart';
import 'package:citizenship_app/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/errors/exceptions.dart';
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

/// ✅ OPTIMIZADO: Entrada de caché con timestamp
class _CacheEntry {
  final AnswerFeedback feedback;
  final DateTime timestamp;

  _CacheEntry({
    required this.feedback,
    required this.timestamp,
  });

  bool isExpired(Duration maxAge) {
    return DateTime.now().difference(timestamp) > maxAge;
  }
}

class QuizRepositoryImpl implements QuizRepository {
  final Gemini _gemini;
  final LoggerService _logger;

  /// ✅ MEJORADO: Caché con timestamp
  final Map<String, _CacheEntry> _cache = {};

  /// Límite máximo de entradas en caché
  static const int _maxCacheSize = 100;
  
  /// ✅ NUEVO: Tiempo de expiración del caché (1 hora)
  static const Duration _cacheExpiration = Duration(hours: 1);

  /// Timeout para llamadas a Gemini
  final Duration timeout;
  
  /// ✅ NUEVO: Rate limiting (máximo 10 llamadas por minuto)
  final List<DateTime> _recentCalls = [];
  static const int _maxCallsPerMinute = 10;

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
    // ✅ NUEVO: Verificar rate limiting
    if (!_canMakeApiCall()) {
      _logger.logWarning('Rate limit reached for Gemini API');
      return const dartz.Left(ServerFailure(
        message: 'Por favor, espera un momento antes de evaluar otra respuesta',
        code: 'rate-limit',
      ));
    }

    // Generar clave de caché
    final cacheKey = _generateCacheKey(questionText, userAnswer);

    // ✅ MEJORADO: Verificar caché con expiración
    if (_cache.containsKey(cacheKey)) {
      final entry = _cache[cacheKey]!;
      
      if (!entry.isExpired(_cacheExpiration)) {
        _logger.logInfo('✅ Returning answer evaluation from cache', data: {
          'questionText': questionText,
          'userAnswer': userAnswer,
          'cacheAge': DateTime.now().difference(entry.timestamp).inMinutes,
        });
        return dartz.Right(entry.feedback);
      } else {
        // Caché expirado, eliminar
        _cache.remove(cacheKey);
        _logger.logInfo('🗑️ Cache entry expired, removing', data: {
          'cacheKey': cacheKey,
        });
      }
    }

    _logger.logInfo('🔄 Checking written answer with AI', data: {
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

      // ✅ NUEVO: Registrar llamada para rate limiting
      _recordApiCall();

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

      // ✅ MEJORADO: Guardar en caché con timestamp
      _addToCache(cacheKey, feedback);

      _logger.logInfo('✅ Answer evaluated successfully', data: {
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
    _logger.logInfo('🧹 Clearing answer evaluation cache', data: {
      'cacheSize': _cache.length,
    });
    _cache.clear();
    _recentCalls.clear();
  }

  /// ✅ NUEVO: Limpia entradas de caché expiradas
  void cleanExpiredCache() {
    final expiredKeys = <String>[];
    
    for (final entry in _cache.entries) {
      if (entry.value.isExpired(_cacheExpiration)) {
        expiredKeys.add(entry.key);
      }
    }
    
    for (final key in expiredKeys) {
      _cache.remove(key);
    }
    
    if (expiredKeys.isNotEmpty) {
      _logger.logInfo('🗑️ Cleaned expired cache entries', data: {
        'removedCount': expiredKeys.length,
        'remainingCount': _cache.length,
      });
    }
  }

  /// ✅ NUEVO: Verifica si se puede hacer una llamada a la API (rate limiting)
  bool _canMakeApiCall() {
    // Limpiar llamadas antiguas (más de 1 minuto)
    final oneMinuteAgo = DateTime.now().subtract(const Duration(minutes: 1));
    _recentCalls.removeWhere((time) => time.isBefore(oneMinuteAgo));
    
    // Verificar si excede el límite
    return _recentCalls.length < _maxCallsPerMinute;
  }

  /// ✅ NUEVO: Registra una llamada a la API
  void _recordApiCall() {
    _recentCalls.add(DateTime.now());
  }

  /// ✅ NUEVO: Obtiene estadísticas del caché (para debugging)
  Map<String, dynamic> getCacheStats() {
    // Limpiar expirados primero
    cleanExpiredCache();
    
    return {
      'totalEntries': _cache.length,
      'maxSize': _maxCacheSize,
      'expirationMinutes': _cacheExpiration.inMinutes,
      'recentApiCalls': _recentCalls.length,
      'rateLimitRemaining': _maxCallsPerMinute - _recentCalls.length,
    };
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

  /// ✅ MEJORADO: Añade entrada al caché con timestamp
  void _addToCache(String key, AnswerFeedback feedback) {
    // Si el caché está lleno, eliminar la entrada más antigua (FIFO)
    if (_cache.length >= _maxCacheSize) {
      final firstKey = _cache.keys.first;
      _cache.remove(firstKey);
      _logger.logInfo('🗑️ Cache limit reached, removing oldest entry');
    }

    _cache[key] = _CacheEntry(
      feedback: feedback,
      timestamp: DateTime.now(),
    );
    
    _logger.logInfo('💾 Answer evaluation cached', data: {
      'cacheSize': _cache.length,
    });
  }
}
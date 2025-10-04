// lib/features/quiz/domain/repositories/quiz_repository.dart

import 'package:dartz/dartz.dart' as dartz;
import 'package:citizenship_app/features/quiz/domain/entities/answer_feedback.dart';
import 'package:citizenship_app/core/errors/failures.dart';

/// Repositorio para operaciones de quiz
/// Maneja la evaluación de respuestas usando IA
abstract class QuizRepository {
  /// Evalúa una respuesta escrita usando IA (Gemini)
  /// 
  /// [context] Contexto del quiz (ej: "U.S. Civics Test")
  /// [questionText] El texto de la pregunta
  /// [acceptableAnswers] Lista de respuestas correctas aceptables
  /// [userAnswer] La respuesta del usuario
  /// 
  /// Returns [Right(AnswerFeedback)] con la evaluación y feedback
  /// Returns [Left(ServerFailure)] si hay error de red o con la IA
  /// Returns [Left(DataFailure)] si la respuesta de IA es inválida
  Future<dartz.Either<Failure, AnswerFeedback>> checkWrittenAnswer({
    required String context,
    required String questionText,
    required List<String> acceptableAnswers,
    required String userAnswer,
  });

  /// Limpia el caché de respuestas evaluadas
  void clearCache();
}
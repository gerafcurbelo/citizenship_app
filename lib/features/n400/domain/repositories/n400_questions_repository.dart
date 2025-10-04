// lib/features/n400/domain/repositories/n400_questions_repository.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';
import 'package:citizenship_app/core/errors/failures.dart';

/// Repositorio de preguntas N-400
/// Define el contrato para obtener las preguntas de la entrevista
abstract class N400QuestionsRepository {
  /// Obtiene todas las preguntas N-400
  /// 
  /// Las preguntas se cachean automáticamente para optimizar el rendimiento
  /// 
  /// Returns [Right(List<N400QuestionEntity>)] si la operación es exitosa
  /// Returns [Left(DataFailure)] si hay algún error
  Future<Either<DataFailure, List<N400QuestionEntity>>> getAllQuestions();

  /// Obtiene preguntas filtradas por tema
  /// 
  /// [theme] Tema a filtrar (ej: "Hijos", "Matrimonio", "Viajes")
  /// 
  /// Returns [Right(List<N400QuestionEntity>)] con las preguntas del tema
  /// Returns [Left(DataFailure)] si hay algún error
  Future<Either<DataFailure, List<N400QuestionEntity>>> getQuestionsByTheme(
    String theme,
  );

  /// Obtiene preguntas filtradas por dificultad
  /// 
  /// [difficulty] Nivel de dificultad ("easy", "medium", "hard")
  /// 
  /// Returns [Right(List<N400QuestionEntity>)] con las preguntas del nivel
  /// Returns [Left(DataFailure)] si hay algún error
  Future<Either<DataFailure, List<N400QuestionEntity>>> getQuestionsByDifficulty(
    String difficulty,
  );

  /// Obtiene una pregunta específica por ID
  /// 
  /// [questionId] ID de la pregunta
  /// 
  /// Returns [Right(N400QuestionEntity)] si se encuentra la pregunta
  /// Returns [Left(DataFailure)] si no existe o hay error
  Future<Either<DataFailure, N400QuestionEntity>> getQuestionById(
    int questionId,
  );

  /// Obtiene todos los temas disponibles
  /// 
  /// Returns [Right(List<String>)] con la lista de temas únicos
  /// Returns [Left(DataFailure)] si hay algún error
  Future<Either<DataFailure, List<String>>> getAllThemes();

  /// Limpia el caché de preguntas
  /// Útil para forzar una recarga desde Firestore
  void clearCache();
}
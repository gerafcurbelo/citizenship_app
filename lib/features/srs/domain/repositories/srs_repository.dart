// lib/features/srs/domain/repositories/srs_repository.dart

import 'package:dartz/dartz.dart' as dartz;
import 'package:citizenship_app/features/srs/domain/entities/srs_data_entity.dart';
import 'package:citizenship_app/core/errors/failures.dart';

/// Repositorio del Sistema de Repetición Espaciada (SRS)
/// Maneja el almacenamiento y recuperación de datos de aprendizaje del usuario
abstract class SrsRepository {
  /// Obtiene los datos de SRS para una única pregunta de un usuario
  /// 
  /// Si la pregunta nunca ha sido respondida, devuelve datos iniciales
  /// 
  /// Returns [Right(SrsDataEntity)] con los datos del SRS
  /// Returns [Left(DataFailure)] si hay algún error
  Future<dartz.Either<DataFailure, SrsDataEntity>> getSrsData(
    String userId,
    int questionId,
  );

  /// Actualiza los datos de SRS para una única pregunta después de ser respondida
  /// 
  /// [userId] ID del usuario
  /// [questionId] ID de la pregunta
  /// [wasCorrect] Si la respuesta fue correcta
  /// 
  /// Returns [Right(void)] si la actualización es exitosa
  /// Returns [Left(DataFailure)] si hay algún error
  Future<dartz.Either<DataFailure, void>> updateSrsData(
    String userId,
    int questionId,
    bool wasCorrect,
  );

  /// Actualiza los datos de SRS para múltiples preguntas a la vez
  /// 
  /// Usado para ejercicios de matching donde se evalúan varias preguntas juntas
  /// Usa batch writes para eficiencia
  /// 
  /// [userId] ID del usuario
  /// [results] Mapa de questionId -> wasCorrect
  /// 
  /// Returns [Right(void)] si la actualización es exitosa
  /// Returns [Left(DataFailure)] si hay algún error
  Future<dartz.Either<DataFailure, void>> updateMultipleSrsData(
    String userId,
    Map<int, bool> results,
  );

  /// Obtiene todas las preguntas que deben ser revisadas hoy
  /// 
  /// Útil para implementar la funcionalidad de "Práctica diaria"
  /// 
  /// Returns [Right(List<int>)] con los IDs de preguntas a revisar
  /// Returns [Left(DataFailure)] si hay algún error
  Future<dartz.Either<DataFailure, List<int>>> getQuestionsForReview(
    String userId,
  );

  /// Obtiene estadísticas del progreso del usuario
  /// 
  /// Returns [Right(SrsStats)] con las estadísticas
  /// Returns [Left(DataFailure)] si hay algún error
  Future<dartz.Either<DataFailure, SrsStats>> getUserStats(String userId);
}

/// Estadísticas del SRS del usuario
class SrsStats {
  final int totalQuestions;
  final int reviewedQuestions;
  final int masteredQuestions; // strength >= 5
  final int questionsForToday;
  final int currentStreak; // días consecutivos de estudio

  const SrsStats({
    required this.totalQuestions,
    required this.reviewedQuestions,
    required this.masteredQuestions,
    required this.questionsForToday,
    required this.currentStreak,
  });
}
// lib/features/civics_lessons/domain/repositories/civics_repository.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/core/errors/failures.dart';

/// Repositorio de preguntas de civismo
/// Define el contrato para obtener las preguntas educativas
abstract class CivicsRepository {
  /// Obtiene todas las preguntas de civismo desde Firestore
  /// 
  /// Las preguntas se cachean automáticamente para optimizar el rendimiento
  /// 
  /// Returns [Right(List<QuestionEntity>)] si la operación es exitosa
  /// Returns [Left(DataFailure)] si hay algún error
  Future<Either<DataFailure, List<QuestionEntity>>> getCivicsQuestions();
  
  /// Limpia el caché de preguntas
  /// Útil para forzar una recarga desde Firestore
  void clearCache();
}
// lib/features/srs/domain/services/srs_service.dart

import 'package:citizenship_app/features/srs/domain/entities/srs_data_entity.dart';

/// Servicio de Sistema de Repetición Espaciada (SRS)
/// Implementa un algoritmo inspirado en Duolingo y SuperMemo
class SrsService {
  /// Intervalos base para cada nivel de fuerza (en días)
  /// Similar a Duolingo: progresión exponencial suave
  static const List<int> _intervals = [
    1,    // Strength 0: Review mañana
    2,    // Strength 1: 2 días
    4,    // Strength 2: 4 días
    7,    // Strength 3: 1 semana
    14,   // Strength 4: 2 semanas
    30,   // Strength 5: 1 mes (considerado "dominado")
    60,   // Strength 6: 2 meses
    90,   // Strength 7+: 3 meses (máximo)
  ];

  /// Máximo nivel de fuerza
  static const int _maxStrength = 7;

  /// Calcula los nuevos datos de SRS basados en el resultado de una respuesta
  ///
  /// Algoritmo mejorado que considera:
  /// - Respuestas correctas: incrementa strength y aumenta intervalo
  /// - Respuestas incorrectas: reduce strength pero no resetea a 0
  /// - Mantiene memoria parcial del progreso previo
  SrsDataEntity calculateNextReview(SrsDataEntity currentData, bool wasCorrect) {
    if (wasCorrect) {
      return _handleCorrectAnswer(currentData);
    } else {
      return _handleIncorrectAnswer(currentData);
    }
  }

  /// Maneja respuesta correcta
  SrsDataEntity _handleCorrectAnswer(SrsDataEntity currentData) {
    // Incrementar strength (hasta el máximo)
    final newStrength = (currentData.strength + 1).clamp(0, _maxStrength);

    // Obtener intervalo base para este nivel
    final intervalDays = _intervals[newStrength];

    // Calcular fecha de próxima revisión
    final nextReviewDate = DateTime.now().add(Duration(days: intervalDays));

    return SrsDataEntity(
      strength: newStrength,
      nextReviewDate: nextReviewDate,
      lastReviewed: DateTime.now(),
    );
  }

  /// Maneja respuesta incorrecta
  /// Estilo Duolingo: no resetea completamente, solo retrocede
  SrsDataEntity _handleIncorrectAnswer(SrsDataEntity currentData) {
    // Retroceder strength, pero mantener algún progreso
    // Si strength era 4, baja a 2 (no a 0)
    final int newStrength;
    if (currentData.strength <= 1) {
      newStrength = 0; // Si era muy nuevo, sí resetear
    } else {
      // Retroceder aprox. a la mitad
      newStrength = (currentData.strength / 2).floor();
    }

    // Intervalo más corto para reforzar
    final intervalDays = newStrength == 0 ? 1 : _intervals[newStrength];

    return SrsDataEntity(
      strength: newStrength,
      nextReviewDate: DateTime.now().add(Duration(days: intervalDays)),
      lastReviewed: DateTime.now(),
    );
  }

  /// Calcula si una pregunta está "dominada" (mastered)
  /// Estilo Duolingo: strength >= 5
  bool isMastered(SrsDataEntity data) {
    return data.strength >= 5;
  }

  /// Calcula el porcentaje de progreso hacia dominar una pregunta
  /// 0-100%
  int getMasteryProgress(SrsDataEntity data) {
    return ((data.strength / 5) * 100).clamp(0, 100).toInt();
  }

  /// Calcula si una pregunta necesita revisión hoy
  bool needsReview(SrsDataEntity data) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final reviewDate = DateTime(
      data.nextReviewDate.year,
      data.nextReviewDate.month,
      data.nextReviewDate.day,
    );

    return reviewDate.isBefore(today) || reviewDate.isAtSameMomentAs(today);
  }

  /// Calcula la "urgencia" de revisar una pregunta (0-100)
  /// 100 = muy urgente (pasó mucho tiempo)
  /// 0 = no urgente (recién revisada)
  int getReviewUrgency(SrsDataEntity data) {
    if (!needsReview(data)) return 0;

    final now = DateTime.now();
    final daysOverdue = now.difference(data.nextReviewDate).inDays;

    // Más días de retraso = más urgente
    // Máximo 100
    return (daysOverdue * 10).clamp(0, 100);
  }
}
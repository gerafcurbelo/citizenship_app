// lib/features/quiz/domain/entities/srs_data_entity.dart

class SrsDataEntity {
  final int strength;
  final DateTime nextReviewDate;
  final DateTime lastReviewed;

  const SrsDataEntity({
    required this.strength,
    required this.nextReviewDate,
    required this.lastReviewed,
  });

  // Constructor por defecto para una pregunta nunca antes vista
  factory SrsDataEntity.initial() {
    return SrsDataEntity(
      strength: 0,
      nextReviewDate: DateTime.now(),
      lastReviewed: DateTime.now(),
    );
  }
}
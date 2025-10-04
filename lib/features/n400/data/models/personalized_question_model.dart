// lib/features/n400/data/models/personalized_question_model.dart

import 'package:citizenship_app/features/n400/domain/entities/personalized_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';

class PersonalizedQuestionModel extends PersonalizedQuestionEntity {
  const PersonalizedQuestionModel({
    required super.baseQuestion,
    required super.personalizedAnswer,
    required super.personalizedFollowUpAnswers,
    required super.isApplicable,
    required super.placeholderValues,
  });

  /// Factory para crear desde entidad (útil para conversiones)
  factory PersonalizedQuestionModel.fromEntity(
    PersonalizedQuestionEntity entity,
  ) {
    return PersonalizedQuestionModel(
      baseQuestion: entity.baseQuestion,
      personalizedAnswer: entity.personalizedAnswer,
      personalizedFollowUpAnswers: entity.personalizedFollowUpAnswers,
      isApplicable: entity.isApplicable,
      placeholderValues: entity.placeholderValues,
    );
  }

  /// Convierte a Map (por si quieres cachear localmente)
  Map<String, dynamic> toMap() {
    return {
      'baseQuestionId': baseQuestion.id,
      'personalizedAnswer': personalizedAnswer,
      'personalizedFollowUpAnswers': personalizedFollowUpAnswers,
      'isApplicable': isApplicable,
      'placeholderValues': placeholderValues,
    };
  }

  /// Crea desde Map (para caché local)
  factory PersonalizedQuestionModel.fromMap(
    Map<String, dynamic> map,
    N400QuestionEntity baseQuestion,
  ) {
    return PersonalizedQuestionModel(
      baseQuestion: baseQuestion,
      personalizedAnswer: map['personalizedAnswer'] ?? '',
      personalizedFollowUpAnswers:
          List<String>.from(map['personalizedFollowUpAnswers'] ?? []),
      isApplicable: map['isApplicable'] ?? true,
      placeholderValues:
          Map<String, String>.from(map['placeholderValues'] ?? {}),
    );
  }
}
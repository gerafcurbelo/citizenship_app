// lib/features/civics_lessons/domain/entities/enriched_question_entity.dart

import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';

/// Pregunta enriquecida con datos dinámicos de Wikidata
class EnrichedQuestionEntity extends QuestionEntity {
  final String? dynamicImageUrl;
  final Map<String, dynamic>? additionalInfo;

  const EnrichedQuestionEntity({
    required super.id,
    required super.sectionEn,
    required super.sectionEs,
    required super.topicEn,
    required super.topicEs,
    required super.questionTextEn,
    required super.questionTextEs,
    required super.isLocalApiQuestion,
    required super.localAnswerKey,
    required super.correctAcceptableAnswersEn,
    required super.correctAcceptableAnswersEs,
    required super.distractorsEn,
    required super.distractorsEs,
    required super.is6520Question,
    required super.imageUrl,
    required super.sourceUrl,
    required super.multiSelectRecommended,
    required super.recommendedSelections,
    required super.explanationEn,
    required super.explanationEs,
    required super.audioUrlEn,
    required super.tagsEn,
    required super.tagsEs,
    this.dynamicImageUrl,
    this.additionalInfo,
  });

  /// Crea una EnrichedQuestion desde una QuestionEntity normal
  factory EnrichedQuestionEntity.fromQuestion(
    QuestionEntity question, {
    String? dynamicImageUrl,
    Map<String, dynamic>? additionalInfo,
  }) {
    return EnrichedQuestionEntity(
      id: question.id,
      sectionEn: question.sectionEn,
      sectionEs: question.sectionEs,
      topicEn: question.topicEn,
      topicEs: question.topicEs,
      questionTextEn: question.questionTextEn,
      questionTextEs: question.questionTextEs,
      isLocalApiQuestion: question.isLocalApiQuestion,
      localAnswerKey: question.localAnswerKey,
      correctAcceptableAnswersEn: question.correctAcceptableAnswersEn,
      correctAcceptableAnswersEs: question.correctAcceptableAnswersEs,
      distractorsEn: question.distractorsEn,
      distractorsEs: question.distractorsEs,
      is6520Question: question.is6520Question,
      imageUrl: question.imageUrl,
      sourceUrl: question.sourceUrl,
      multiSelectRecommended: question.multiSelectRecommended,
      recommendedSelections: question.recommendedSelections,
      explanationEn: question.explanationEn,
      explanationEs: question.explanationEs,
      audioUrlEn: question.audioUrlEn,
      tagsEn: question.tagsEn,
      tagsEs: question.tagsEs,
      dynamicImageUrl: dynamicImageUrl,
      additionalInfo: additionalInfo,
    );
  }

  /// Obtiene la URL de imagen prioritaria (dinámica si existe, sino la estática)
  String? get effectiveImageUrl => dynamicImageUrl ?? imageUrl;

  @override
  List<Object?> get props => [
        ...super.props,
        dynamicImageUrl,
        additionalInfo,
      ];
}
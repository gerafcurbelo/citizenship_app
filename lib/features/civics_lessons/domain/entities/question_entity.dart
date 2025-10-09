// lib/features/civics_lessons/domain/entities/question_entity.dart
import 'package:equatable/equatable.dart';

class QuestionEntity extends Equatable {
  final int id;
  final String sectionEn;
  final String sectionEs;
  final String topicEn;
  final String topicEs;
  final String questionTextEn;
  final String questionTextEs;
  final bool isLocalApiQuestion;
  final String localAnswerKey;
  final List<String> correctAcceptableAnswersEn;
  final List<String> correctAcceptableAnswersEs;
  final List<String> distractorsEn;
  final List<String> distractorsEs;
  final bool is6520Question;
  final String? imageUrl;
  final String? sourceUrl;
  final bool multiSelectRecommended;
  final int recommendedSelections;
  final String explanationEn;
  final String explanationEs;
  final String audioUrlEn;
  final List<String> tagsEn;
  final List<String> tagsEs;

  const QuestionEntity({
    required this.id,
    required this.sectionEn,
    required this.sectionEs,
    required this.topicEn,
    required this.topicEs,
    required this.questionTextEn,
    required this.questionTextEs,
    required this.isLocalApiQuestion,
    required this.localAnswerKey,
    required this.correctAcceptableAnswersEn,
    required this.correctAcceptableAnswersEs,
    required this.distractorsEn,
    required this.distractorsEs,
    required this.is6520Question,
    required this.imageUrl,
    required this.sourceUrl,
    required this.multiSelectRecommended,
    required this.recommendedSelections,
    required this.explanationEn,
    required this.explanationEs,
    required this.audioUrlEn,
    required this.tagsEn,
    required this.tagsEs,
  });

  @override
  List<Object?> get props => [
        id,
        sectionEn,
        sectionEs,
        topicEn,
        topicEs,
        questionTextEn,
        questionTextEs,
        isLocalApiQuestion,
        localAnswerKey,
        correctAcceptableAnswersEn,
        correctAcceptableAnswersEs,
        distractorsEn,
        distractorsEs,
        is6520Question,
        imageUrl,
        sourceUrl,
        multiSelectRecommended,
        recommendedSelections,
        explanationEn,
        explanationEs,
        audioUrlEn,
        tagsEn,
        tagsEs,
      ];
}

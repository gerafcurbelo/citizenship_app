// lib/features/civics_lessons/domain/entities/question_entity.dart
import 'package:equatable/equatable.dart';

class QuestionEntity extends Equatable {
  final int id;
  final String sectionEn;
  final String topicEn;
  final String questionTextEn;
  final String questionTextEs;
  final List<String> correctAcceptableAnswersEn;
  final String audioUrlEn;
  final List<String> distractorsEn;

  const QuestionEntity({
    required this.id,
    required this.sectionEn,
    required this.topicEn,
    required this.questionTextEn,
    required this.questionTextEs,
    required this.correctAcceptableAnswersEn,
    required this.audioUrlEn,
    required this.distractorsEn,
  });

  @override
  List<Object?> get props => [id, sectionEn,topicEn, questionTextEn, questionTextEs, correctAcceptableAnswersEn, audioUrlEn, distractorsEn];
}
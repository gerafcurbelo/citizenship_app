// lib/features/civics_lessons/data/models/question_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';

class QuestionModel extends QuestionEntity {
  const QuestionModel({
    required super.id,
    required super.sectionEn,
    required super.topicEn,
    required super.questionTextEn,
    required super.questionTextEs,
    required super.correctAcceptableAnswersEn,
    required super.distractorsEn,
    required super.audioUrlEn,
  });

  factory QuestionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuestionModel(
      id: data['id'] ?? 0,
      sectionEn: data['sectionEn'] ?? '',
      topicEn: data['topicEn'] ?? '',
      questionTextEn: data['questionTextEn'] ?? '',
      questionTextEs: data['questionTextEs'] ?? '',
      // Firestore devuelve una lista de `dynamic`, la convertimos a `String`
      correctAcceptableAnswersEn: List<String>.from(data['correctAcceptableAnswersEn'] ?? []),
      audioUrlEn: data['audioUrlEn'] ?? '', distractorsEn: [...List<String>.from(data['distractorsEn'] ?? [])],
    );
  }
}
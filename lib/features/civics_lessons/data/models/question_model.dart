// lib/features/civics_lessons/data/models/question_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';

class QuestionModel extends QuestionEntity {
  const QuestionModel({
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
  });

  factory QuestionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return QuestionModel(
      id: data['id'] ?? 0,
      sectionEn: data['sectionEn'] ?? '',
      sectionEs: data['sectionEs'] ?? '',
      topicEn: data['topicEn'] ?? '',
      topicEs: data['topicEs'] ?? '',
      questionTextEn: data['questionTextEn'] ?? '',
      questionTextEs: data['questionTextEs'] ?? '',
      isLocalApiQuestion: data['isLocalApiQuestion'] ?? false,
      localAnswerKey: data['localAnswerKey'] ?? '',
      correctAcceptableAnswersEn: List<String>.from(data['correctAcceptableAnswersEn'] ?? []),
      correctAcceptableAnswersEs: List<String>.from(data['correctAcceptableAnswersEs'] ?? []),
      distractorsEn: List<String>.from(data['distractorsEn'] ?? []),
      distractorsEs: List<String>.from(data['distractorsEs'] ?? []),
      is6520Question: data['is6520Question'] ?? false,
      imageUrl: data['imageUrl'],
      sourceUrl: data['sourceUrl'],
      multiSelectRecommended: data['multiSelectRecommended'] ?? false,
      recommendedSelections: data['recommendedSelections'] ?? 1,
      explanationEn: data['explanationEn'] ?? '',
      explanationEs: data['explanationEs'] ?? '',
      audioUrlEn: data['audioUrlEn'] ?? '',
      tagsEn: List<String>.from(data['tagsEn'] ?? []),
      tagsEs: List<String>.from(data['tagsEs'] ?? []),
    );
  }

  /// Convierte un modelo a JSON para guardar en Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sectionEn': sectionEn,
      'sectionEs': sectionEs,
      'topicEn': topicEn,
      'topicEs': topicEs,
      'questionTextEn': questionTextEn,
      'questionTextEs': questionTextEs,
      'isLocalApiQuestion': isLocalApiQuestion,
      'localAnswerKey': localAnswerKey,
      'correctAcceptableAnswersEn': correctAcceptableAnswersEn,
      'correctAcceptableAnswersEs': correctAcceptableAnswersEs,
      'distractorsEn': distractorsEn,
      'distractorsEs': distractorsEs,
      'is6520Question': is6520Question,
      'imageUrl': imageUrl,
      'sourceUrl': sourceUrl,
      'multiSelectRecommended': multiSelectRecommended,
      'recommendedSelections': recommendedSelections,
      'explanationEn': explanationEn,
      'explanationEs': explanationEs,
      'audioUrlEn': audioUrlEn,
      'tagsEn': tagsEn,
      'tagsEs': tagsEs,
    };
  }
}

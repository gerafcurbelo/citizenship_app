// lib/features/n400/data/models/n400_question_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';

class N400QuestionModel extends N400QuestionEntity {
  const N400QuestionModel({
    required super.id,
    required super.part,
    required super.section,
    required super.theme,
    required super.mainQuestion,
    required super.mainQuestionEn,
    required super.explanationEs,
    required super.explanationEn,
    required super.difficulty,
    required super.requiredDocuments,
    required super.keyVocabulary,
    required super.variations,
    required super.possibleAnswers,
    required super.commonMistakes,
    required super.followUpQuestions,
  });

  /// Convierte desde Firestore DocumentSnapshot
  factory N400QuestionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return N400QuestionModel(
      id: data['id'] ?? 0,
      part: data['part'] ?? '',
      section: data['section'] ?? '',
      theme: data['theme'] ?? '',
      mainQuestion: data['mainQuestion'] ?? '',
      mainQuestionEn: data['mainQuestionEn'] ?? '',
      explanationEs: data['explanationEs'] ?? '',
      explanationEn: data['explanationEn'] ?? '',
      difficulty: data['difficulty'] ?? 'medium',
      requiredDocuments: List<String>.from(data['requiredDocuments'] ?? []),
      keyVocabulary: (data['keyVocabulary'] as List<dynamic>?)
              ?.map((v) => KeyVocabularyModel.fromMap(v as Map<String, dynamic>))
              .toList() ??
          [],
      variations: List<String>.from(data['variations'] ?? []),
      possibleAnswers: List<String>.from(data['possibleAnswers'] ?? []),
      commonMistakes: (data['commonMistakes'] as List<dynamic>?)
              ?.map((m) => CommonMistakeModel.fromMap(m as Map<String, dynamic>))
              .toList() ??
          [],
      followUpQuestions: (data['followUpQuestions'] as List<dynamic>?)
              ?.map((fq) => FollowUpQuestionModel.fromMap(fq as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Convierte a Map para Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'part': part,
      'section': section,
      'theme': theme,
      'mainQuestion': mainQuestion,
      'mainQuestionEn': mainQuestionEn,
      'explanationEs': explanationEs,
      'explanationEn': explanationEn,
      'difficulty': difficulty,
      'requiredDocuments': requiredDocuments,
      'keyVocabulary': keyVocabulary
          .map((kv) => KeyVocabularyModel.toMap(kv))
          .toList(),
      'variations': variations,
      'possibleAnswers': possibleAnswers,
      'commonMistakes': commonMistakes
          .map((cm) => CommonMistakeModel.toMap(cm))
          .toList(),
      'followUpQuestions': followUpQuestions
          .map((fq) => FollowUpQuestionModel.toMap(fq))
          .toList(),
    };
  }
}

// Helper classes para nested objects
class KeyVocabularyModel {
  static KeyVocabulary fromMap(Map<String, dynamic> map) {
    return KeyVocabulary(
      term: map['term'] ?? '',
      translation: map['translation'] ?? '',
      definition: map['definition'] ?? '',
    );
  }

  static Map<String, dynamic> toMap(KeyVocabulary vocab) {
    return {
      'term': vocab.term,
      'translation': vocab.translation,
      'definition': vocab.definition,
    };
  }
}

class CommonMistakeModel {
  static CommonMistake fromMap(Map<String, dynamic> map) {
    return CommonMistake(
      mistake: map['mistake'] ?? '',
      correction: map['correction'] ?? '',
    );
  }

  static Map<String, dynamic> toMap(CommonMistake mistake) {
    return {
      'mistake': mistake.mistake,
      'correction': mistake.correction,
    };
  }
}

class FollowUpQuestionModel {
  static FollowUpQuestion fromMap(Map<String, dynamic> map) {
    return FollowUpQuestion(
      questionEn: map['questionEn'] ?? '',
      questionEs: map['questionEs'] ?? '',
      explanation: map['explanation'] ?? '',
      answerTemplate: map['answerTemplate'] ?? '',
    );
  }

  static Map<String, dynamic> toMap(FollowUpQuestion fq) {
    return {
      'questionEn': fq.questionEn,
      'questionEs': fq.questionEs,
      'explanation': fq.explanation,
      'answerTemplate': fq.answerTemplate,
    };
  }
}
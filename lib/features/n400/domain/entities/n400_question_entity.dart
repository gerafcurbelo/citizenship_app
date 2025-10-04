// lib/features/n400/domain/entities/n400_question_entity.dart

import 'package:equatable/equatable.dart';

class N400QuestionEntity extends Equatable {
  final int id;
  final String part;                    // "Parte 11. Información sobre sus hijos"
  final String section;                 // "11A - Número total de hijos"
  final String theme;                   // "Hijos"
  final String mainQuestion;            // "¿Cuántos hijos tiene?"
  final String mainQuestionEn;          // "How many children do you have?"
  final String explanationEs;
  final String explanationEn;
  final String difficulty;              // "easy", "medium", "hard"
  final List<String> requiredDocuments;
  final List<KeyVocabulary> keyVocabulary;
  final List<String> variations;        // Variaciones de la pregunta
  final List<String> possibleAnswers;   // Plantillas de respuesta
  final List<CommonMistake> commonMistakes;
  final List<FollowUpQuestion> followUpQuestions;

  const N400QuestionEntity({
    required this.id,
    required this.part,
    required this.section,
    required this.theme,
    required this.mainQuestion,
    required this.mainQuestionEn,
    required this.explanationEs,
    required this.explanationEn,
    required this.difficulty,
    required this.requiredDocuments,
    required this.keyVocabulary,
    required this.variations,
    required this.possibleAnswers,
    required this.commonMistakes,
    required this.followUpQuestions,
  });

  @override
  List<Object?> get props => [
        id,
        part,
        section,
        theme,
        mainQuestionEn,
        difficulty,
      ];

  /// Obtiene una variación aleatoria de la pregunta
  String getRandomVariation() {
    if (variations.isEmpty) return mainQuestionEn;
    variations.shuffle();
    return variations.first;
  }

  /// Obtiene el nivel de dificultad como número
  int get difficultyLevel {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return 1;
      case 'medium':
        return 2;
      case 'hard':
        return 3;
      default:
        return 2;
    }
  }
}

/// Vocabulario clave relacionado con la pregunta
class KeyVocabulary extends Equatable {
  final String term;
  final String translation;
  final String definition;

  const KeyVocabulary({
    required this.term,
    required this.translation,
    required this.definition,
  });

  @override
  List<Object?> get props => [term, translation];
}

/// Errores comunes al responder
class CommonMistake extends Equatable {
  final String mistake;
  final String correction;

  const CommonMistake({
    required this.mistake,
    required this.correction,
  });

  @override
  List<Object?> get props => [mistake, correction];
}

/// Preguntas de seguimiento que puede hacer el oficial
class FollowUpQuestion extends Equatable {
  final String questionEn;
  final String questionEs;
  final String explanation;
  final String answerTemplate;

  const FollowUpQuestion({
    required this.questionEn,
    required this.questionEs,
    required this.explanation,
    required this.answerTemplate,
  });

  @override
  List<Object?> get props => [questionEn, questionEs];
}
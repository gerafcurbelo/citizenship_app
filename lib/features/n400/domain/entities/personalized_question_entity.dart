// lib/features/n400/domain/entities/personalized_question_entity.dart

import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';

class PersonalizedQuestionEntity extends Equatable {
  final N400QuestionEntity baseQuestion;
  final String personalizedAnswer;       // "I have 2 children in total."
  final List<String> personalizedFollowUpAnswers;
  final bool isApplicable;               // false si el usuario no tiene hijos
  final Map<String, String> placeholderValues; // {"{Number}": "2"}

  const PersonalizedQuestionEntity({
    required this.baseQuestion,
    required this.personalizedAnswer,
    required this.personalizedFollowUpAnswers,
    required this.isApplicable,
    required this.placeholderValues,
  });

  @override
  List<Object?> get props => [
        baseQuestion,
        personalizedAnswer,
        isApplicable,
      ];

  /// Obtiene una respuesta de seguimiento específica
  String? getFollowUpAnswer(int index) {
    if (index < personalizedFollowUpAnswers.length) {
      return personalizedFollowUpAnswers[index];
    }
    return null;
  }

  /// Verifica si tiene preguntas de seguimiento
  bool get hasFollowUpQuestions => personalizedFollowUpAnswers.isNotEmpty;

  /// Obtiene el tema de la pregunta
  String get theme => baseQuestion.theme;

  /// Obtiene la dificultad
  String get difficulty => baseQuestion.difficulty;
}
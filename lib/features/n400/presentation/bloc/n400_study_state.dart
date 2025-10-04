// lib/features/n400/presentation/bloc/n400_study_state.dart

part of 'n400_study_bloc.dart';

abstract class N400StudyState extends Equatable {
  const N400StudyState();

  @override
  List<Object?> get props => [];
}

class N400StudyInitial extends N400StudyState {}

class N400StudyLoading extends N400StudyState {}

class N400StudyLoaded extends N400StudyState {
  final List<PersonalizedQuestionEntity> questions;
  final List<PersonalizedQuestionEntity> allQuestions;
  final List<String> availableThemes;
  final String? currentTheme;
  final String? currentDifficulty;

  const N400StudyLoaded({
    required this.questions,
    required this.allQuestions,
    this.availableThemes = const [],
    this.currentTheme,
    this.currentDifficulty,
  });

  @override
  List<Object?> get props => [
        questions,
        allQuestions,
        availableThemes,
        currentTheme,
        currentDifficulty,
      ];

  N400StudyLoaded copyWith({
    List<PersonalizedQuestionEntity>? questions,
    List<PersonalizedQuestionEntity>? allQuestions,
    List<String>? availableThemes,
    String? currentTheme,
    String? currentDifficulty,
  }) {
    return N400StudyLoaded(
      questions: questions ?? this.questions,
      allQuestions: allQuestions ?? this.allQuestions,
      availableThemes: availableThemes ?? this.availableThemes,
      currentTheme: currentTheme ?? this.currentTheme,
      currentDifficulty: currentDifficulty ?? this.currentDifficulty,
    );
  }

  /// Agrupa preguntas por tema
  Map<String, List<PersonalizedQuestionEntity>> get questionsByTheme {
    final grouped = <String, List<PersonalizedQuestionEntity>>{};
    for (var question in questions) {
      final theme = question.baseQuestion.theme;
      grouped.putIfAbsent(theme, () => []).add(question);
    }
    return grouped;
  }
}

class N400StudyError extends N400StudyState {
  final String message;

  const N400StudyError(this.message);

  @override
  List<Object?> get props => [message];
}
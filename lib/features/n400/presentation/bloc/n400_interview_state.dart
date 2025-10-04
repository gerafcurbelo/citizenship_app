// lib/features/n400/presentation/bloc/n400_interview_state.dart

part of 'n400_interview_cubit.dart';

enum N400InterviewStatus { inProgress, answered, completed }

class N400InterviewState extends Equatable {
  final List<PersonalizedQuestionEntity> questions;
  final int currentQuestionIndex;
  final Map<int, String> answers; // questionId -> userAnswer
  final Map<int, double> scores; // questionId -> similarity score
  final String? lastAnswer;
  final double? lastScore;
  final List<String> suggestions;
  final N400InterviewStatus status;

  const N400InterviewState({
    required this.questions,
    required this.currentQuestionIndex,
    required this.answers,
    required this.scores,
    this.lastAnswer,
    this.lastScore,
    this.suggestions = const [],
    this.status = N400InterviewStatus.inProgress,
  });

  @override
  List<Object?> get props => [
        questions,
        currentQuestionIndex,
        answers,
        scores,
        lastAnswer,
        lastScore,
        suggestions,
        status,
      ];

  N400InterviewState copyWith({
    List<PersonalizedQuestionEntity>? questions,
    int? currentQuestionIndex,
    Map<int, String>? answers,
    Map<int, double>? scores,
    String? lastAnswer,
    double? lastScore,
    List<String>? suggestions,
    N400InterviewStatus? status,
  }) {
    return N400InterviewState(
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      scores: scores ?? this.scores,
      lastAnswer: lastAnswer,
      lastScore: lastScore,
      suggestions: suggestions ?? this.suggestions,
      status: status ?? this.status,
    );
  }

  PersonalizedQuestionEntity? get currentQuestion {
    if (currentQuestionIndex < questions.length) {
      return questions[currentQuestionIndex];
    }
    return null;
  }

  int get progress => ((currentQuestionIndex + 1) / questions.length * 100).toInt();

  double get averageScore {
    if (scores.isEmpty) return 0.0;
    return scores.values.reduce((a, b) => a + b) / scores.length;
  }

  bool get isComplete => status == N400InterviewStatus.completed;

  bool get hasAnsweredCurrent {
    final current = currentQuestion;
    if (current == null) return false;
    return answers.containsKey(current.baseQuestion.id);
  }
}
// lib/features/quiz/presentation/bloc/quiz_state.dart
part of 'quiz_cubit.dart';

enum ExerciseType { multipleChoice, fillInTheBlank, writtenAnswer, spokenAnswer, matching }
enum QuizStatus { initial, loading, inProgress, answered, complete, error }

class QuizState extends Equatable {
  final QuizStatus status;
  final List<QuestionEntity> questions;
  final int currentQuestionIndex;
  final List<String> shuffledOptions;
  final String? selectedAnswer;
  final bool? isCorrect;
  final int score;
  final String? errorMessage;
  final ExerciseType currentExerciseType;
  final String? feedback;
  final Evaluation evaluation;
  final List<QuestionEntity> matchingQuestions;
  final List<String> shuffledMatchingAnswers;
  final Map<int, String> selectedPairs;
  final String? quizContext; // 👈 1. AÑADIDA LA PROPIEDAD

  const QuizState({
    this.status = QuizStatus.initial,
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.shuffledOptions = const [],
    this.selectedAnswer,
    this.isCorrect,
    this.score = 0,
    this.errorMessage,
    this.currentExerciseType = ExerciseType.multipleChoice,
    this.feedback,
    this.evaluation = Evaluation.none,
    this.matchingQuestions = const [],
    this.shuffledMatchingAnswers = const [],
    this.selectedPairs = const {},
    this.quizContext, // 👈 2. AÑADIDO AL CONSTRUCTOR
  });

  QuestionEntity get currentQuestion => questions[currentQuestionIndex];

  @override
  List<Object?> get props => [
        status, questions, currentQuestionIndex, shuffledOptions, 
        selectedAnswer, isCorrect, score, errorMessage, 
        currentExerciseType, feedback, evaluation, matchingQuestions, 
        shuffledMatchingAnswers, selectedPairs, quizContext // 👈 3. AÑADIDO A PROPS
      ];
  
  QuizState copyWith({
    QuizStatus? status,
    List<QuestionEntity>? questions,
    int? currentQuestionIndex,
    List<String>? shuffledOptions,
    ValueGetter<String?>? selectedAnswer,
    ValueGetter<bool?>? isCorrect,
    int? score,
    String? errorMessage,
    ExerciseType? currentExerciseType,
    ValueGetter<String?>? feedback,
    Evaluation? evaluation,
    List<QuestionEntity>? matchingQuestions,
    List<String>? shuffledMatchingAnswers,
    Map<int, String>? selectedPairs,
    String? quizContext, // 👈 4. AÑADIDO A COPYWITH
  }) {
    return QuizState(
      status: status ?? this.status,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      shuffledOptions: shuffledOptions ?? this.shuffledOptions,
      selectedAnswer: selectedAnswer != null ? selectedAnswer() : this.selectedAnswer,
      isCorrect: isCorrect != null ? isCorrect() : this.isCorrect,
      score: score ?? this.score,
      errorMessage: errorMessage ?? this.errorMessage,
      currentExerciseType: currentExerciseType ?? this.currentExerciseType,
      feedback: feedback != null ? feedback() : this.feedback,
      evaluation: evaluation ?? this.evaluation,
      matchingQuestions: matchingQuestions ?? this.matchingQuestions,
      shuffledMatchingAnswers: shuffledMatchingAnswers ?? this.shuffledMatchingAnswers,
      selectedPairs: selectedPairs ?? this.selectedPairs,
      quizContext: quizContext ?? this.quizContext, // 👈 4. AÑADIDO A COPYWITH
    );
  }
}
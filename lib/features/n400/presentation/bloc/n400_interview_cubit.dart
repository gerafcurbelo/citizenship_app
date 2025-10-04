// lib/features/n400/presentation/bloc/n400_interview_cubit.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/n400/domain/entities/personalized_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/services/question_personalization_service.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

part 'n400_interview_state.dart';

class N400InterviewCubit extends Cubit<N400InterviewState> {
  final QuestionPersonalizationService _personalizationService;
  final LoggerService _logger;

  N400InterviewCubit({
    required QuestionPersonalizationService personalizationService,
    required LoggerService logger,
    required List<PersonalizedQuestionEntity> questions,
  })  : _personalizationService = personalizationService,
        _logger = logger,
        super(N400InterviewState(
          questions: questions,
          currentQuestionIndex: 0,
          answers: {},
          scores: {},
        )) {
    _logger.logInfo('Interview practice started', data: {
      'totalQuestions': questions.length,
    });

    _logger.logScreenView('N400_Interview_Practice');
  }

  void answerQuestion(String answer) {
    final currentQuestion = state.currentQuestion;
    if (currentQuestion == null) return;

    _logger.logInfo('User answered question', data: {
      'questionId': currentQuestion.baseQuestion.id,
      'answerLength': answer.length,
    });

    // Calcular similitud con la respuesta ideal
    final score = _personalizationService.calculateSimilarity(
      answer,
      currentQuestion.personalizedAnswer,
    );

    // Obtener sugerencias
    final suggestions = _personalizationService.getSuggestions(
      currentQuestion,
      answer,
    );

    final newAnswers = Map<int, String>.from(state.answers);
    newAnswers[currentQuestion.baseQuestion.id] = answer;

    final newScores = Map<int, double>.from(state.scores);
    newScores[currentQuestion.baseQuestion.id] = score;

    _logger.logEvent('n400_question_answered', parameters: {
      'questionId': currentQuestion.baseQuestion.id,
      'score': score.toInt(),
      'theme': currentQuestion.theme,
    });

    emit(state.copyWith(
      answers: newAnswers,
      scores: newScores,
      lastAnswer: answer,
      lastScore: score,
      suggestions: suggestions,
      status: N400InterviewStatus.answered,
    ));
  }

  void nextQuestion() {
    if (state.currentQuestionIndex < state.questions.length - 1) {
      _logger.logInfo('Moving to next question', data: {
        'nextIndex': state.currentQuestionIndex + 1,
      });

      emit(state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex + 1,
        lastAnswer: null,
        lastScore: null,
        suggestions: [],
        status: N400InterviewStatus.inProgress,
      ));
    } else {
      _completeInterview();
    }
  }

  void previousQuestion() {
    if (state.currentQuestionIndex > 0) {
      _logger.logInfo('Moving to previous question', data: {
        'previousIndex': state.currentQuestionIndex - 1,
      });

      emit(state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex - 1,
        lastAnswer: null,
        lastScore: null,
        suggestions: [],
        status: N400InterviewStatus.inProgress,
      ));
    }
  }

  void _completeInterview() {
    final averageScore = state.scores.values.isEmpty
        ? 0.0
        : state.scores.values.reduce((a, b) => a + b) / state.scores.length;

    _logger.logInfo('Interview completed', data: {
      'totalQuestions': state.questions.length,
      'answered': state.answers.length,
      'averageScore': averageScore,
    });

    _logger.logEvent('n400_interview_completed', parameters: {
      'totalQuestions': state.questions.length,
      'averageScore': averageScore.toInt(),
    });

    emit(state.copyWith(
      status: N400InterviewStatus.completed,
    ));
  }

  void retryInterview() {
    _logger.logInfo('Retrying interview');

    _logger.logEvent('n400_interview_retry');

    emit(N400InterviewState(
      questions: state.questions,
      currentQuestionIndex: 0,
      answers: {},
      scores: {},
    ));
  }
}
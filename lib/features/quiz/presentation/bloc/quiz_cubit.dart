// lib/features/quiz/presentation/bloc/quiz_cubit.dart

import 'package:bloc/bloc.dart';
import 'package:citizenship_app/features/quiz/domain/entities/evaluation.dart';
import 'package:equatable/equatable.dart';
import 'dart:math';
import 'package:flutter/material.dart';

import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/quiz/domain/usecases/check_written_answer.dart';
import 'package:citizenship_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

part 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  final SrsRepository _srsRepository;
  final CheckWrittenAnswer _checkWrittenAnswer;
  final AuthBloc _authBloc;
  final LoggerService _logger;

  QuizCubit({
    required SrsRepository srsRepository,
    required AuthBloc authBloc,
    required CheckWrittenAnswer checkWrittenAnswer,
    required LoggerService logger,
  })  : _srsRepository = srsRepository,
        _authBloc = authBloc,
        _checkWrittenAnswer = checkWrittenAnswer,
        _logger = logger,
        super(const QuizState());

  void startQuiz(List<QuestionEntity> questions, {String? context}) {
    if (questions.isEmpty) {
      _logger.logWarning('Cannot start quiz - no questions provided');
      emit(state.copyWith(
        status: QuizStatus.error,
        errorMessage: "No questions for this topic.",
      ));
      return;
    }

    _logger.logInfo('Starting quiz', data: {
      'questionCount': questions.length,
      'context': context,
    });

    _logger.logScreenView('Quiz', screenClass: context);

    final firstQuestion = questions.first;
    final exerciseType = _determineExerciseType(firstQuestion);

    if (exerciseType == ExerciseType.matching) {
      _setupMatchingExercise(questions);
      return;
    }

    List<String> shuffledOptions = [];
    if (exerciseType == ExerciseType.multipleChoice) {
      shuffledOptions = _generateMultipleChoiceOptions(firstQuestion);
    }

    emit(state.copyWith(
      status: QuizStatus.inProgress,
      questions: questions,
      currentExerciseType: exerciseType,
      shuffledOptions: shuffledOptions,
      currentQuestionIndex: 0,
      score: 0,
      quizContext: context,
      selectedAnswer: () => null,
      isCorrect: () => null,
      feedback: () => null,
      evaluation: Evaluation.none,
      matchingQuestions: [],
      shuffledMatchingAnswers: [],
      selectedPairs: {},
    ));

    _logger.logEvent('quiz_started', parameters: {
      'context': context ?? 'unknown',
      'questionCount': questions.length,
      'firstExerciseType': exerciseType.name,
    });
  }

  Future<void> submitWrittenAnswer(String userAnswer) async {
    emit(state.copyWith(status: QuizStatus.loading));

    _logger.logInfo('Submitting written answer', data: {
      'questionId': state.currentQuestion.id,
      'userAnswer': userAnswer,
    });

    final result = await _checkWrittenAnswer(
      context: state.quizContext ?? 'a general knowledge question',
      questionText: state.currentQuestion.questionTextEn,
      acceptableAnswers: state.currentQuestion.correctAcceptableAnswersEn,
      userAnswer: userAnswer,
    );

    result.fold(
      (failure) {
        _logger.logError(
          'Failed to check written answer',
          data: {
            'questionId': state.currentQuestion.id,
            'error': failure.message,
          },
        );

        emit(state.copyWith(
          status: QuizStatus.error,
          errorMessage: failure.message,
        ));
      },
      (feedback) {
        final wasCorrect = feedback.evaluation == Evaluation.correct ||
            feedback.evaluation == Evaluation.partiallyCorrect;
        final newScore = wasCorrect ? state.score + 1 : state.score;

        _logger.logInfo('Answer evaluated', data: {
          'questionId': state.currentQuestion.id,
          'evaluation': feedback.evaluation.name,
          'wasCorrect': wasCorrect,
        });

        emit(state.copyWith(
          status: QuizStatus.answered,
          evaluation: feedback.evaluation,
          score: newScore,
          feedback: () => feedback.feedback,
        ));

        _logger.logEvent('answer_submitted', parameters: {
          'questionId': state.currentQuestion.id,
          'exerciseType': 'written',
          'evaluation': feedback.evaluation.name,
        });

        _saveResult(wasCorrect);
      },
    );
  }

  void submitMatchingAnswers() {
    final authState = _authBloc.state;
    if (authState is! Authenticated) {
      _logger.logWarning('Cannot submit matching - user not authenticated');
      return;
    }

    _logger.logInfo('Submitting matching answers', data: {
      'questionCount': state.matchingQuestions.length,
    });

    final Map<int, bool> results = {};
    int correctMatches = 0;

    for (final question in state.matchingQuestions) {
      final correctAnswer = question.correctAcceptableAnswersEn.first;
      final userAnswer = state.selectedPairs[question.id];
      final wasCorrect = userAnswer == correctAnswer;
      results[question.id] = wasCorrect;

      if (wasCorrect) {
        correctMatches++;
      }
    }

    _srsRepository.updateMultipleSrsData(authState.user.uid, results);

    final newScore = state.score + correctMatches;
    final wasCorrectOverall =
        correctMatches == state.matchingQuestions.length;

    _logger.logInfo('Matching answers evaluated', data: {
      'totalQuestions': state.matchingQuestions.length,
      'correctMatches': correctMatches,
    });

    _logger.logEvent('matching_answered', parameters: {
      'totalQuestions': state.matchingQuestions.length,
      'correctMatches': correctMatches,
      'wasCorrectOverall': wasCorrectOverall,
    });

    emit(state.copyWith(
      status: QuizStatus.answered,
      score: newScore,
      isCorrect: () => wasCorrectOverall,
      feedback: () =>
          'You matched $correctMatches out of ${state.matchingQuestions.length} correctly.',
      matchingQuestions: state.matchingQuestions,
      shuffledMatchingAnswers: state.shuffledMatchingAnswers,
      selectedPairs: state.selectedPairs,
    ));
  }

  void _saveResult(bool isCorrect) {
    final authState = _authBloc.state;
    if (authState is Authenticated) {
      _logger.logInfo('Saving quiz result', data: {
        'questionId': state.currentQuestion.id,
        'isCorrect': isCorrect,
      });

      _srsRepository.updateSrsData(
        authState.user.uid,
        state.currentQuestion.id,
        isCorrect,
      );
    } else {
      _logger.logWarning('Cannot save result - user not authenticated');
    }
  }

  // Continuación de QuizCubit...

  void _setupMatchingExercise(List<QuestionEntity> allTopicQuestions) {
    final allQuestions = List<QuestionEntity>.from(allTopicQuestions)
      ..shuffle();

    final List<QuestionEntity> finalQuestions = [];
    final List<String> finalCorrectAnswers = [];
    final Set<String> uniqueQuestionTexts = {};
    final Set<String> uniqueAnswerTexts = {};

    for (var candidateQuestion in allQuestions) {
      if (finalQuestions.length >= 4) break;

      if (candidateQuestion.correctAcceptableAnswersEn.isEmpty) continue;

      final oneCorrectAnswer =
          (candidateQuestion.correctAcceptableAnswersEn..shuffle()).first;
      var questionText = candidateQuestion.questionTextEn;

      // Normalizar preguntas genéricas
      if (questionText.toLowerCase().contains('name one') ||
          questionText.toLowerCase().contains('what are two') ||
          questionText.toLowerCase().contains('there were 13')) {
        questionText = 'Name a right or position related to this topic.';
      }

      // Verificar duplicados
      if (uniqueQuestionTexts.contains(questionText) ||
          uniqueAnswerTexts.contains(oneCorrectAnswer)) {
        continue;
      }

      uniqueQuestionTexts.add(questionText);
      uniqueAnswerTexts.add(oneCorrectAnswer);
      finalCorrectAnswers.add(oneCorrectAnswer);

      finalQuestions.add(QuestionEntity(
  id: candidateQuestion.id,
  sectionEn: candidateQuestion.sectionEn,
  sectionEs: candidateQuestion.sectionEs ?? '',
  topicEn: candidateQuestion.topicEn,
  topicEs: candidateQuestion.topicEs ?? '',
  questionTextEn: questionText,
  questionTextEs: candidateQuestion.questionTextEs,
  isLocalApiQuestion: candidateQuestion.isLocalApiQuestion,
  localAnswerKey: candidateQuestion.localAnswerKey ?? '',
  correctAcceptableAnswersEn: [oneCorrectAnswer],
  correctAcceptableAnswersEs: candidateQuestion.correctAcceptableAnswersEs ?? [],
  distractorsEn: candidateQuestion.distractorsEn,
  distractorsEs: candidateQuestion.distractorsEs ?? [],
  is6520Question: candidateQuestion.is6520Question,
  imageUrl: candidateQuestion.imageUrl,
  sourceUrl: candidateQuestion.sourceUrl,
  multiSelectRecommended: candidateQuestion.multiSelectRecommended,
  recommendedSelections: candidateQuestion.recommendedSelections,
  explanationEn: candidateQuestion.explanationEn,
  explanationEs: candidateQuestion.explanationEs,
  audioUrlEn: candidateQuestion.audioUrlEn,
  tagsEn: candidateQuestion.tagsEn ?? [],
  tagsEs: candidateQuestion.tagsEs ?? [],
));}

    final shuffledAnswers = List<String>.from(finalCorrectAnswers)..shuffle();

    _logger.logInfo('Matching exercise setup', data: {
      'questionCount': finalQuestions.length,
    });

    emit(state.copyWith(
      status: QuizStatus.inProgress,
      currentExerciseType: ExerciseType.matching,
      questions: allTopicQuestions,
      matchingQuestions: finalQuestions,
      shuffledMatchingAnswers: shuffledAnswers,
      selectedPairs: {},
      selectedAnswer: () => null,
      isCorrect: () => null,
      feedback: () => null,
      evaluation: Evaluation.none,
    ));
  }

  void processAnswer(bool isCorrect, {String? feedback}) {
    final newScore = isCorrect ? state.score + 1 : state.score;

    _logger.logInfo('Processing answer', data: {
      'questionId': state.currentQuestion.id,
      'isCorrect': isCorrect,
    });

    emit(state.copyWith(
      status: QuizStatus.answered,
      isCorrect: () => isCorrect,
      score: newScore,
      feedback: () => feedback,
    ));

    _logger.logEvent('answer_processed', parameters: {
      'questionId': state.currentQuestion.id,
      'isCorrect': isCorrect,
    });

    _saveResult(isCorrect);
  }

  void selectAnswer(String answer) {
    if (state.status == QuizStatus.inProgress) {
      emit(state.copyWith(selectedAnswer: () => answer));
    }
  }

  void unselectMatchingPair(int questionId) {
    final newPairs = Map<int, String>.from(state.selectedPairs);
    newPairs.remove(questionId);
    emit(state.copyWith(selectedPairs: newPairs));
  }

  void submitAnswer() {
    if (state.selectedAnswer == null) return;

    final isCorrect = state.currentQuestion.correctAcceptableAnswersEn
        .contains(state.selectedAnswer);

    final feedback = isCorrect
        ? 'Correct!'
        : 'Incorrect. One of the correct answers is: "${state.currentQuestion.correctAcceptableAnswersEn.first}"';

    processAnswer(isCorrect, feedback: feedback);
  }

  void nextQuestion() {
    if (state.currentQuestionIndex >= state.questions.length - 1) {
      _logger.logInfo('Quiz completed', data: {
        'finalScore': state.score,
        'totalQuestions': state.questions.length,
      });

      _logger.logEvent('quiz_completed', parameters: {
        'score': state.score,
        'totalQuestions': state.questions.length,
        'context': state.quizContext ?? 'unknown',
      });

      emit(state.copyWith(status: QuizStatus.complete));
      return;
    }

    final nextIndex = state.currentQuestionIndex + 1;
    final nextQuestion = state.questions[nextIndex];
    final exerciseType = _determineExerciseType(nextQuestion);

    if (exerciseType == ExerciseType.matching) {
      _setupMatchingExercise(state.questions);
      return;
    }

    List<String> shuffledOptions = [];
    if (exerciseType == ExerciseType.multipleChoice) {
      shuffledOptions = _generateMultipleChoiceOptions(nextQuestion);
    }

    emit(state.copyWith(
      status: QuizStatus.inProgress,
      currentQuestionIndex: nextIndex,
      currentExerciseType: exerciseType,
      shuffledOptions: shuffledOptions,
      selectedAnswer: () => null,
      isCorrect: () => null,
      feedback: () => null,
      evaluation: Evaluation.none,
      matchingQuestions: [],
      shuffledMatchingAnswers: [],
      selectedPairs: {},
    ));
  }

  void selectMatchingPair(int questionId, String answer) {
    if (state.selectedPairs.containsValue(answer)) return;

    final newPairs = Map<int, String>.from(state.selectedPairs);
    newPairs[questionId] = answer;
    emit(state.copyWith(selectedPairs: newPairs));
  }

  ExerciseType _determineExerciseType(QuestionEntity question) {
    final random = Random();
    final chance = random.nextDouble();

    if (chance < 0.20 && state.questions.length >= 4) {
      return ExerciseType.matching;
    } else if (chance < 0.45 &&
        question.correctAcceptableAnswersEn.isNotEmpty &&
        question.correctAcceptableAnswersEn.first.split(' ').length >= 3) {
      return ExerciseType.fillInTheBlank;
    } else if (chance < 0.75) {
      return random.nextBool()
          ? ExerciseType.writtenAnswer
          : ExerciseType.spokenAnswer;
    } else {
      return ExerciseType.multipleChoice;
    }
  }

  List<String> _generateMultipleChoiceOptions(QuestionEntity question) {
    final options = <String>[];
    if (question.correctAcceptableAnswersEn.isNotEmpty) {
      options.add((question.correctAcceptableAnswersEn..shuffle()).first);
    }
    final distractors = List<String>.from(question.distractorsEn)..shuffle();
    options.addAll(distractors.take(3));
    options.shuffle();
    return options;
  }

  @override
  Future<void> close() {
    _logger.logInfo('QuizCubit closing', data: {
      'finalScore': state.score,
      'context': state.quizContext,
    });
    return super.close();
  }
}
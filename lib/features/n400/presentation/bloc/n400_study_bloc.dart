// lib/features/n400/presentation/bloc/n400_study_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/n400/domain/entities/personalized_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/usecases/personalize_questions.dart';
import 'package:citizenship_app/features/n400/domain/usecases/get_n400_themes.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

part 'n400_study_event.dart';
part 'n400_study_state.dart';

class N400StudyBloc extends Bloc<N400StudyEvent, N400StudyState> {
  final PersonalizeQuestions _personalizeQuestions;
  final GetN400Themes _getThemes;
  final LoggerService _logger;

  N400StudyBloc({
    required PersonalizeQuestions personalizeQuestions,
    required GetN400Themes getThemes,
    required LoggerService logger,
  })  : _personalizeQuestions = personalizeQuestions,
        _getThemes = getThemes,
        _logger = logger,
        super(N400StudyInitial()) {
    on<LoadPersonalizedQuestions>(_onLoadPersonalizedQuestions);
    on<LoadThemes>(_onLoadThemes);
    on<FilterByTheme>(_onFilterByTheme);
    on<FilterByDifficulty>(_onFilterByDifficulty);
  }

  Future<void> _onLoadPersonalizedQuestions(
    LoadPersonalizedQuestions event,
    Emitter<N400StudyState> emit,
  ) async {
    emit(N400StudyLoading());
    _logger.logInfo('Loading personalized N-400 questions', data: {
      'userId': event.userId,
      'theme': event.theme,
      'difficulty': event.difficulty,
    });

    final result = await _personalizeQuestions(
      userId: event.userId,
      theme: event.theme,
      difficulty: event.difficulty,
    );

    result.fold(
      (failure) {
        _logger.logError('Failed to load personalized questions', data: {
          'error': failure.message,
        });
        emit(N400StudyError(failure.message));
      },
      (questions) {
        _logger.logInfo('Personalized questions loaded', data: {
          'count': questions.length,
        });

        _logger.logEvent('n400_study_loaded', parameters: {
          'questionCount': questions.length,
          'theme': event.theme ?? 'all',
        });

        emit(N400StudyLoaded(
          questions: questions,
          allQuestions: questions,
          currentTheme: event.theme,
          currentDifficulty: event.difficulty,
        ));
      },
    );
  }

  Future<void> _onLoadThemes(
    LoadThemes event,
    Emitter<N400StudyState> emit,
  ) async {
    final result = await _getThemes();

    result.fold(
      (failure) {
        _logger.logWarning('Failed to load themes', data: {
          'error': failure.message,
        });
      },
      (themes) {
        _logger.logInfo('Themes loaded', data: {
          'themeCount': themes.length,
          'themes': themes,
        });

        if (state is N400StudyLoaded) {
          final currentState = state as N400StudyLoaded;
          emit(currentState.copyWith(availableThemes: themes));
        }
      },
    );
  }

  void _onFilterByTheme(
    FilterByTheme event,
    Emitter<N400StudyState> emit,
  ) {
    if (state is N400StudyLoaded) {
      final currentState = state as N400StudyLoaded;

      _logger.logInfo('Filtering questions by theme', data: {
        'theme': event.theme,
      });

      final filtered = event.theme == null
          ? currentState.allQuestions
          : currentState.allQuestions
              .where((q) => q.baseQuestion.theme == event.theme)
              .toList();

      _logger.logEvent('n400_filter_by_theme', parameters: {
        'theme': event.theme ?? 'all',
        'resultCount': filtered.length,
      });

      emit(currentState.copyWith(
        questions: filtered,
        currentTheme: event.theme,
      ));
    }
  }

  void _onFilterByDifficulty(
    FilterByDifficulty event,
    Emitter<N400StudyState> emit,
  ) {
    if (state is N400StudyLoaded) {
      final currentState = state as N400StudyLoaded;

      _logger.logInfo('Filtering questions by difficulty', data: {
        'difficulty': event.difficulty,
      });

      final filtered = event.difficulty == null
          ? currentState.allQuestions
          : currentState.allQuestions
              .where((q) => q.baseQuestion.difficulty == event.difficulty)
              .toList();

      _logger.logEvent('n400_filter_by_difficulty', parameters: {
        'difficulty': event.difficulty ?? 'all',
        'resultCount': filtered.length,
      });

      emit(currentState.copyWith(
        questions: filtered,
        currentDifficulty: event.difficulty,
      ));
    }
  }
}
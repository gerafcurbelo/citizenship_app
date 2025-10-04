// lib/features/civics_lessons/presentation/bloc/civics_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/domain/usecases/get_civics_questions.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

part 'civics_event.dart';
part 'civics_state.dart';

class CivicsBloc extends Bloc<CivicsEvent, CivicsState> {
  final GetCivicsQuestions _getCivicsQuestions;
  final LoggerService _logger;

  CivicsBloc({
    required GetCivicsQuestions getCivicsQuestions,
    required LoggerService logger,
  })  : _getCivicsQuestions = getCivicsQuestions,
        _logger = logger,
        super(CivicsInitial()) {
    on<LoadCivicsQuestions>(_onLoadCivicsQuestions);
  }

  Future<void> _onLoadCivicsQuestions(
    LoadCivicsQuestions event,
    Emitter<CivicsState> emit,
  ) async {
    emit(CivicsLoading());
    _logger.logInfo('Loading civics questions');

    final result = await _getCivicsQuestions();

    result.fold(
      (failure) {
        _logger.logError(
          'Failed to load civics questions',
          data: {
            'error': failure.message,
            'code': failure.code,
          },
        );
        emit(CivicsError(failure.message));
      },
      (questions) {
        _logger.logInfo('Civics questions loaded successfully', data: {
          'questionCount': questions.length,
        });

        // Agrupar por sección para analytics
        final sectionCounts = <String, int>{};
        for (var question in questions) {
          sectionCounts[question.sectionEn] = 
              (sectionCounts[question.sectionEn] ?? 0) + 1;
        }

        _logger.logEvent('civics_questions_displayed', parameters: {
          'totalQuestions': questions.length,
          'sections': sectionCounts.length,
        });

        emit(CivicsLoaded(questions));
      },
    );
  }
}
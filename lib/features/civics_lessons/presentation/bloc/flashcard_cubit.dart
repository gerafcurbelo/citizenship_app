// lib/features/civics_lessons/presentation/bloc/flashcard_cubit.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/auth/domain/usecases/update_user_progress.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

part 'flashcard_state.dart';

class FlashcardCubit extends Cubit<FlashcardState> {
  final UpdateUserProgress _updateUserProgress;
  final AuthBloc _authBloc;
  final LoggerService _logger;

  FlashcardCubit({
    required UpdateUserProgress updateUserProgress,
    required AuthBloc authBloc,
    required LoggerService logger,
    required String topic,
    required List<QuestionEntity> questions,
    required int initialProgress,
  })  : _updateUserProgress = updateUserProgress,
        _authBloc = authBloc,
        _logger = logger,
        super(FlashcardState(
  status: FlashcardStatus.success,
  topic: topic,
  questions: questions,
  currentUserProgressIndex: initialProgress,
  // 👇 AÑADIDO: Inicia la vista en la página correcta
  currentPageIndex: initialProgress > 0 ? initialProgress : 0,
)) {
    _logger.logInfo('FlashcardCubit created', data: {
      'topic': topic,
      'initialProgress': initialProgress,
      'totalQuestions': questions.length,
    });

    _logger.logScreenView('Flashcards', screenClass: topic);
  }

  void pageChanged(int newIndex) {
    final state = this.state;
    _logger.logInfo('Page change attempted', data: {
      'newIndex': newIndex,
      'currentPageIndex': state.currentPageIndex,
      'currentUserProgressIndex': state.currentUserProgressIndex,
    });

    // Si se intenta avanzar
    if (newIndex > state.currentPageIndex) {
  final frontierCardIndex = state.currentUserProgressIndex + 1;

  // Si se intenta avanzar sin haber volteado la tarjeta frontera...
  if (state.currentPageIndex >= frontierCardIndex &&
      !state.flippedCardIndices.contains(state.currentPageIndex)) {
    _logger.logInfo('Page change blocked - frontier card not flipped', data: {
      'currentPageIndex': state.currentPageIndex,
      'frontierCardIndex': frontierCardIndex,
    });
    _logger.logEvent('flashcard_swipe_blocked', parameters: {
      'topic': state.topic,
      'cardIndex': state.currentPageIndex,
    });

    // 1. SOLO emitimos el estado para mostrar el popup.
    emit(state.copyWith(showForceFlipPopup: true));
    return; // Detenemos la ejecución aquí.
  }
}

    _logger.logInfo('Page change allowed', data: {'newIndex': newIndex});
// 2. Si el cambio es válido, actualizamos el índice Y nos aseguramos de que el popup se oculte.
emit(state.copyWith(
  currentPageIndex: newIndex,
  showForceFlipPopup: false, 
));

    _logger.logEvent('flashcard_page_changed', parameters: {
      'topic': state.topic,
      'newIndex': newIndex,
    });
  }

  void cardFlipped(int cardIndex) {
    final state = this.state;
    _logger.logInfo('Card flipped', data: {
      'cardIndex': cardIndex,
      'currentUserProgressIndex': state.currentUserProgressIndex,
    });

    // Agregar a la lista de cartas volteadas en esta sesión
    final newFlippedIndices = Set<int>.from(state.flippedCardIndices)
      ..add(cardIndex);
    emit(state.copyWith(flippedCardIndices: newFlippedIndices));

    _logger.logEvent('flashcard_flipped', parameters: {
      'topic': state.topic,
      'cardIndex': cardIndex,
      'isNewProgress': cardIndex > state.currentUserProgressIndex,
    });

    // Si es una carta nueva (mayor al progreso guardado), guardar
    if (cardIndex > state.currentUserProgressIndex) {
      _logger.logInfo('New progress detected, saving...', data: {
        'oldProgress': state.currentUserProgressIndex,
        'newProgress': cardIndex,
      });
      _saveProgress(cardIndex);
    } else {
      _logger.logInfo('Previously viewed card, not saving');
    }
  }

  Future<void> _saveProgress(int newIndex) async {
    final authState = _authBloc.state;

    if (authState is! Authenticated) {
      _logger.logWarning('Cannot save progress - user not authenticated');
      return;
    }

    final userId = authState.user.uid;
    final isCompleted = newIndex == state.questions.length - 1;

    _logger.logInfo('Saving progress to Firestore', data: {
      'userId': userId,
      'topic': state.topic,
      'newIndex': newIndex,
      'isCompleted': isCompleted,
    });

    // Actualizar el estado local primero (optimistic update)
    emit(state.copyWith(currentUserProgressIndex: newIndex));

    // Guardar en Firestore
    final result = await _updateUserProgress(
      userId: userId,
      topic: state.topic,
      newIndex: newIndex,
      isCompleted: isCompleted,
    );

    result.fold(
      (failure) {
        _logger.logError(
          'Failed to save flashcard progress',
          data: {
            'userId': userId,
            'topic': state.topic,
            'newIndex': newIndex,
            'error': failure.message,
          },
        );

        // Opcional: Mostrar error al usuario
        // Podrías agregar un campo 'errorMessage' al estado
        // emit(state.copyWith(errorMessage: failure.message));
      },
      (_) {
        _logger.logInfo('Progress saved successfully', data: {
          'topic': state.topic,
          'newIndex': newIndex,
        });

        if (isCompleted) {
          _logger.logEvent('topic_completed', parameters: {
            'topic': state.topic,
            'questionCount': state.questions.length,
          });
        }
      },
    );
  }

  @override
  Future<void> close() {
    _logger.logInfo('FlashcardCubit closing', data: {'topic': state.topic});
    return super.close();
  }
}
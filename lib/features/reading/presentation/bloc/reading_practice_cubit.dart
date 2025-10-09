// lib/features/reading/presentation/bloc/reading_practice_cubit.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/reading/data/repositories/reading_repository_impl.dart';
import 'package:citizenship_app/features/reading/domain/entities/reading_sentence_entity.dart';
import 'package:citizenship_app/features/quiz/domain/entities/evaluation.dart';
import 'package:citizenship_app/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:citizenship_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

part 'reading_practice_state.dart';

class ReadingPracticeCubit extends Cubit<ReadingPracticeState> {
  final ReadingRepository _readingRepository;
  final QuizRepository _quizRepository;
  final SrsRepository _srsRepository;
  final AuthBloc _authBloc;
  final LoggerService _logger;

  ReadingPracticeCubit({
    required ReadingRepository readingRepository,
    required QuizRepository quizRepository,
    required SrsRepository srsRepository,
    required AuthBloc authBloc,
    required LoggerService logger,
  })  : _readingRepository = readingRepository,
        _quizRepository = quizRepository,
        _srsRepository = srsRepository,
        _authBloc = authBloc,
        _logger = logger,
        super(const ReadingPracticeState());

  /// Carga las oraciones desde el repositorio
  Future<void> loadSentences() async {
    emit(state.copyWith(status: ReadingStatus.loading));
    final sentences = await _readingRepository.getReadingSentences();
    emit(state.copyWith(
      status: ReadingStatus.success,
      sentences: sentences,
      currentIndex: 0,
    ));
    _logger.logInfo('Reading sentences loaded', data: {'count': sentences.length});
  }

  /// Envía el texto hablado a Gemini para evaluación y actualiza el SRS
  Future<void> submitReadingAttempt(String spokenText) async {
    if (state.currentSentence == null) return;
    
    emit(state.copyWith(status: ReadingStatus.evaluating));
    _logger.logInfo('Submitting reading attempt for evaluation', data: {'sentenceId': state.currentSentence!.id});

    // Aún no hemos creado este método, pero lo haremos en el Paso 5
    // Por ahora, asumiremos que existe y funciona.
    final result = await _quizRepository.checkWrittenAnswer(
      context: 'a US Citizenship reading test',
      questionText: state.currentSentence!.text,
      acceptableAnswers: [state.currentSentence!.text],
      userAnswer: spokenText,
    );

    result.fold(
      (failure) {
        emit(state.copyWith(status: ReadingStatus.error, errorMessage: failure.message));
        _logger.logError('Reading evaluation failed', data: {'error': failure.message});
      },
      (feedback) {
        final wasCorrect = feedback.evaluation == Evaluation.correct;

        // Actualiza el SRS
        _updateSrs(state.currentSentence!.id, wasCorrect);
        
        emit(state.copyWith(
          status: ReadingStatus.success,
          evaluation: feedback.evaluation,
          feedback: feedback.feedback,
        ));
        _logger.logInfo('Reading evaluation successful', data: {'evaluation': feedback.evaluation.name});
      },
    );
  }

  /// Pasa a la siguiente oración en la lista
  void nextSentence() {
    if (state.currentIndex < state.sentences.length - 1) {
      emit(state.copyWith(
        currentIndex: state.currentIndex + 1,
        evaluation: Evaluation.none, // Resetea la evaluación
        feedback: null,
      ));
    } else {
      // Opcional: Manejar el final de la lista (ej. mostrar pantalla de resultados)
      _logger.logInfo('Finished all reading sentences');
    }
  }
  
  /// Helper para actualizar el SRS
  void _updateSrs(int sentenceId, bool wasCorrect) {
    final authState = _authBloc.state;
    if (authState is Authenticated) {
      _srsRepository.updateSrsData(
        authState.user.uid,
        sentenceId,
        wasCorrect,
      );
      _logger.logInfo('SRS data updated for reading sentence', data: {
        'sentenceId': sentenceId,
        'wasCorrect': wasCorrect
      });
    }
  }
}
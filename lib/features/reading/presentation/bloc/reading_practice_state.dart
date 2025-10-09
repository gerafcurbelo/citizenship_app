// lib/features/reading/presentation/bloc/reading_practice_state.dart
part of 'reading_practice_cubit.dart';

// Definimos los posibles estados de nuestra pantalla
enum ReadingStatus { initial, loading, success, listening, evaluating, error }

class ReadingPracticeState extends Equatable {
  final ReadingStatus status;
  final List<ReadingSentenceEntity> sentences;
  final int currentIndex;
  final String? errorMessage;
  
  // Guardaremos aquí el resultado de la evaluación de Gemini
  final Evaluation evaluation;
  final String? feedback;

  const ReadingPracticeState({
    this.status = ReadingStatus.initial,
    this.sentences = const [],
    this.currentIndex = 0,
    this.errorMessage,
    this.evaluation = Evaluation.none,
    this.feedback,
  });

  // Una propiedad útil para obtener la oración actual fácilmente
  ReadingSentenceEntity? get currentSentence {
    if (sentences.isNotEmpty && currentIndex < sentences.length) {
      return sentences[currentIndex];
    }
    return null;
  }
  
  // El método copyWith nos permite crear un nuevo estado basado en el anterior
  ReadingPracticeState copyWith({
    ReadingStatus? status,
    List<ReadingSentenceEntity>? sentences,
    int? currentIndex,
    String? errorMessage,
    Evaluation? evaluation,
    String? feedback,
  }) {
    return ReadingPracticeState(
      status: status ?? this.status,
      sentences: sentences ?? this.sentences,
      currentIndex: currentIndex ?? this.currentIndex,
      errorMessage: errorMessage ?? this.errorMessage,
      evaluation: evaluation ?? this.evaluation,
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props => [
        status,
        sentences,
        currentIndex,
        errorMessage,
        evaluation,
        feedback,
      ];
}
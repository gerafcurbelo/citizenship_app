// lib/features/civics_lessons/presentation/bloc/flashcard_state.dart
part of 'flashcard_cubit.dart';

enum FlashcardStatus { initial, loading, success, error }

class FlashcardState extends Equatable {
  final FlashcardStatus status;
  final List<QuestionEntity> questions;
  final String topic;
  final int currentUserProgressIndex; // Highest index saved in Firestore
  final Set<int> flippedCardIndices; // Cards flipped in this session
  final int currentPageIndex; // The card currently on screen
  final bool showForceFlipPopup; // To trigger the popup

  const FlashcardState({
    this.status = FlashcardStatus.initial,
    this.questions = const [],
    this.topic = '',
    this.currentUserProgressIndex = -1,
    this.flippedCardIndices = const {},
    this.currentPageIndex = 0,
    this.showForceFlipPopup = false,
  });

  // copyWith allows us to create a new state based on the old one
  FlashcardState copyWith({
    FlashcardStatus? status,
    List<QuestionEntity>? questions,
    String? topic,
    int? currentUserProgressIndex,
    Set<int>? flippedCardIndices,
    int? currentPageIndex,
    bool? showForceFlipPopup,
  }) {
    return FlashcardState(
      status: status ?? this.status,
      questions: questions ?? this.questions,
      topic: topic ?? this.topic,
      currentUserProgressIndex: currentUserProgressIndex ?? this.currentUserProgressIndex,
      flippedCardIndices: flippedCardIndices ?? this.flippedCardIndices,
      currentPageIndex: currentPageIndex ?? this.currentPageIndex,
      showForceFlipPopup: showForceFlipPopup ?? this.showForceFlipPopup,
    );
  }

  @override
  List<Object> get props => [
        status,
        questions,
        topic,
        currentUserProgressIndex,
        flippedCardIndices,
        currentPageIndex,
        showForceFlipPopup
      ];
}
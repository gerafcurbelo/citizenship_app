// lib/features/civics_lessons/presentation/widgets/flashcard_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flip_card/flip_card.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/bloc/flashcard_cubit.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/pages/civics_quiz_page.dart';

class FlashcardWidget extends StatelessWidget {
  final QuestionEntity question;
  final int cardIndex;
  final VoidCallback onPlayAudio;

  const FlashcardWidget({
    super.key,
    required this.question,
    required this.cardIndex,
    required this.onPlayAudio,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FlipCard(
            onFlip: () => context.read<FlashcardCubit>().cardFlipped(cardIndex),
            front: _buildCardSide(
              content: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    question.questionTextEn,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    question.questionTextEs,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                  ),
                ],
              ),
            ),
            back: _buildCardSide(
              content: BlocBuilder<FlashcardCubit, FlashcardState>(
                builder: (context, state) {
                  final isLastCard = cardIndex == state.questions.length - 1;
                  final hasCompletedTopic =
                      state.currentUserProgressIndex >= state.questions.length - 1;

                  return SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Possible Answers:',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        ...question.correctAcceptableAnswersEn.map(
                          (answer) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Text(
                              answer,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                        ),
                        if (isLastCard && hasCompletedTopic)
                          Padding(
                            padding: const EdgeInsets.only(top: 24.0),
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.school),
                              label: const Text('Start Mastery Quiz'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                textStyle: const TextStyle(fontSize: 16),
                              ),
                              onPressed: () {
                                // Navegar al quiz del tema actual
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CivicsQuizPage(
                                      questions: state.questions,
                                      topic: state.topic,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 32),
          IconButton.filled(
            icon: const Icon(Icons.volume_up),
            iconSize: 40,
            onPressed: onPlayAudio,
          ),
        ],
      ),
    );
  }

  Widget _buildCardSide({required Widget content}) {
    return Card(
      elevation: 8,
      child: Container(
        constraints: const BoxConstraints(minHeight: 250),
        width: double.infinity,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: content,
          ),
        ),
      ),
    );
  }
}
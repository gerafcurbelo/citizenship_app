// lib/features/quiz/presentation/pages/quiz_page.dart
import 'package:citizenship_app/features/quiz/presentation/widgets/matching_exercise.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/quiz/presentation/bloc/quiz_cubit.dart';
import 'package:citizenship_app/features/quiz/presentation/widgets/fill_in_the_blank_exercise.dart';
import 'package:citizenship_app/features/quiz/presentation/widgets/spoken_answer_exercise.dart';
import 'package:citizenship_app/features/quiz/presentation/widgets/written_answer_exercise.dart';

class CivicsQuizPage extends StatelessWidget {
  final List<QuestionEntity> questions;
  final String topic;

  const CivicsQuizPage({super.key, required this.questions, required this.topic});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<QuizCubit>()..startQuiz(questions),
      child: Scaffold(
        appBar: AppBar(
          title: Text(topic),
          actions: [
            BlocBuilder<QuizCubit, QuizState>(
              builder: (context, state) {
                if (state.status == QuizStatus.inProgress || state.status == QuizStatus.answered) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Center(child: Text('Score: ${state.score}', style: const TextStyle(fontSize: 18))),
                  );
                }
                return const SizedBox.shrink();
              },
            )
          ],
        ),
        body: BlocBuilder<QuizCubit, QuizState>(
          builder: (context, state) {
            if (state.status == QuizStatus.initial || state.status == QuizStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == QuizStatus.complete) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Quiz Complete!', style: Theme.of(context).textTheme.headlineMedium),
                    Text('Your score: ${state.score} / ${state.questions.length}', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      child: const Text('Back to Topics'),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  ],
                ),
              );
            }
            
            switch (state.currentExerciseType) {
              case ExerciseType.multipleChoice:
                return _buildMultipleChoiceView(context, state);

              case ExerciseType.fillInTheBlank:
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: FillInTheBlankExercise(
                    key: ValueKey(state.currentQuestion.id),
                    question: state.currentQuestion,
                    onAnswered: (isCorrect) {
                      context.read<QuizCubit>().processAnswer(isCorrect);
                    },
                  ),
                );

              case ExerciseType.writtenAnswer:
                return WrittenAnswerExercise(
                  key: ValueKey(state.currentQuestion.id),
                  questionTextEn: state.currentQuestion.questionTextEn,
                  questionTextEs: state.currentQuestion.questionTextEs,
                  isAnswered: state.status == QuizStatus.answered,
                  evaluation: state.evaluation,
                  feedback: state.feedback,
                  onAnswered: (answer) {
                    context.read<QuizCubit>().submitWrittenAnswer(answer);
                  },
                );
                case ExerciseType.matching:
                // Añadimos una Key que cambia cuando el status cambia.
                // Esto fuerza a Flutter a reconstruir el widget desde cero.
                return MatchingExercise(key: ValueKey(state.status));

              // 👇 THIS IS THE CORRECTED SECTION
              case ExerciseType.spokenAnswer:
  return SpokenAnswerExercise(
    key: ValueKey(state.currentQuestion.id),
    questionTextEn: state.currentQuestion.questionTextEn,
    questionTextEs: state.currentQuestion.questionTextEs,
    isAnswered: state.status == QuizStatus.answered, // 👈 Pass this
    evaluation: state.evaluation,                   // 👈 Pass this
    feedback: state.feedback,                         // 👈 Pass this
    onAnswered: (answer) {
      context.read<QuizCubit>().submitWrittenAnswer(answer);
    },
  );
            }
          },
        ),
        bottomNavigationBar: BlocBuilder<QuizCubit, QuizState>(
          builder: (context, state) {
            if (state.status == QuizStatus.answered) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  child: const Text('Next Question'),
                  onPressed: () => context.read<QuizCubit>().nextQuestion(),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildMultipleChoiceView(BuildContext context, QuizState state) {
    final cubit = context.read<QuizCubit>();
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(state.currentQuestion.questionTextEn, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(state.currentQuestion.questionTextEs, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontStyle: FontStyle.italic)),
          const Spacer(),
          ...state.shuffledOptions.map((option) {
            return _buildOptionTile(context, state, option);
          }),
          const Spacer(),
          ElevatedButton(
            onPressed: state.selectedAnswer == null ? null : () => cubit.submitAnswer(),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(BuildContext context, QuizState state, String option) {
    final cubit = context.read<QuizCubit>();
    bool isSelected = state.selectedAnswer == option;
    bool isAnswered = state.status == QuizStatus.answered;
    bool isCorrect = state.currentQuestion.correctAcceptableAnswersEn.contains(option);

    Color? tileColor;
    Color? borderColor;
    if (isAnswered) {
      if (isCorrect) {
        tileColor = Colors.green.withOpacity(0.1);
        if (isSelected) borderColor = Colors.green;
      } else if (isSelected) {
        tileColor = Colors.red.withOpacity(0.1);
        borderColor = Colors.red;
      }
    } else if (isSelected) {
      tileColor = Colors.blue.withOpacity(0.1);
    }

    return Card(
      color: tileColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
        side: borderColor != null ? BorderSide(color: borderColor, width: 2) : BorderSide.none,
      ),
      child: ListTile(
        title: Text(option),
        leading: isSelected ? const Icon(Icons.check_box) : const Icon(Icons.check_box_outline_blank),
        onTap: isAnswered ? null : () => cubit.selectAnswer(option),
      ),
    );
  }
}
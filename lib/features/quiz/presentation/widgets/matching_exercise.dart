// lib/features/quiz/presentation/widgets/matching_exercise.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/quiz/presentation/bloc/quiz_cubit.dart';

class MatchingExercise extends StatefulWidget {
  const MatchingExercise({super.key});

  @override
  State<MatchingExercise> createState() => _MatchingExerciseState();
}

class _MatchingExerciseState extends State<MatchingExercise> {
  int? _selectedQuestionId;

  // 👇 1. Lista de colores para dar feedback visual a los pares
  final _pairColors = [
    Colors.blue.shade50,
    Colors.green.shade50,
    Colors.orange.shade50,
    Colors.purple.shade50,
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuizCubit>();
    final state = cubit.state;
    final isAnswered = state.status == QuizStatus.answered;
    final allPairsSelected = state.selectedPairs.length == state.matchingQuestions.length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text(
            isAnswered ? 'Here are the results:' : 'Match the questions with the correct answers:',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              children: [
                _buildColumn('Questions', state.matchingQuestions, true, isAnswered, state),
                const VerticalDivider(width: 24),
                _buildColumn('Answers', state.shuffledMatchingAnswers, false, isAnswered, state),
              ],
            ),
          ),
          if (isAnswered && state.feedback != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(state.feedback!, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            ),
          if (!isAnswered)
            ElevatedButton(
              onPressed: allPairsSelected ? () => cubit.submitMatchingAnswers() : null,
              child: const Text('Check Answers'),
            ),
        ],
      ),
    );
  }

  Widget _buildColumn(String header, List<dynamic> items, bool isQuestionColumn, bool isAnswered, QuizState state) {
    return Expanded(
      child: Column(
        children: [
          Text(header, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                return isQuestionColumn
                    ? _buildQuestionTile(items[index] as QuestionEntity, isAnswered, state)
                    : _buildAnswerTile(items[index] as String, isAnswered, state);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionTile(QuestionEntity question, bool isAnswered, QuizState state) {
    final cubit = context.read<QuizCubit>();
    final isSelected = _selectedQuestionId == question.id;
    final isPaired = state.selectedPairs.containsKey(question.id);
    Color? tileColor;

    if (isAnswered) {
      final correctAnswer = question.correctAcceptableAnswersEn.first;
      final userAnswer = state.selectedPairs[question.id];
      // 👇 2. Lógica de feedback de resultados: Verde para correcto, Rojo para incorrecto
      tileColor = userAnswer == correctAnswer ? Colors.green.shade100 : Colors.red.shade100;
    } else if (isPaired) {
      // 👇 3. Lógica de feedback durante el juego: Colorea los pares
      final pairIndex = state.selectedPairs.keys.toList().indexOf(question.id);
      tileColor = _pairColors[pairIndex % _pairColors.length];
    } else if (isSelected) {
      tileColor = Theme.of(context).primaryColorLight.withOpacity(0.5);
    }

    return Card(
      color: tileColor,
      child: ListTile(
        title: Text(question.questionTextEn, style: const TextStyle(fontSize: 14)),
        selected: isSelected,
        onTap: isAnswered ? null : () {
          setState(() {
            if (isPaired) {
              // Si la pregunta ya tiene un par, la des-enlazamos
              cubit.unselectMatchingPair(question.id);
              _selectedQuestionId = null;
            } else {
              _selectedQuestionId = question.id;
            }
          });
        },
      ),
    );
  }

  Widget _buildAnswerTile(String answer, bool isAnswered, QuizState state) {
    final cubit = context.read<QuizCubit>();
    final isPaired = state.selectedPairs.containsValue(answer);
    Color? tileColor;

    if (isAnswered) {
      final questionId = state.selectedPairs.entries.firstWhere((e) => e.value == answer, orElse: () => const MapEntry(-1, '')).key;
      if (questionId != -1) {
        final question = state.matchingQuestions.firstWhere((q) => q.id == questionId);
        final correctAnswer = question.correctAcceptableAnswersEn.first;
        tileColor = answer == correctAnswer ? Colors.green.shade100 : Colors.red.shade100;
      }
    } else if (isPaired) {
      final pairIndex = state.selectedPairs.values.toList().indexOf(answer);
      tileColor = _pairColors[pairIndex % _pairColors.length];
    }

    return Card(
      color: tileColor,
      child: ListTile(
        title: Text(answer, style: const TextStyle(fontSize: 14)),
        enabled: !isPaired,
        onTap: isAnswered || _selectedQuestionId == null || isPaired
            ? null
            : () {
                cubit.selectMatchingPair(_selectedQuestionId!, answer);
                setState(() {
                  _selectedQuestionId = null;
                });
              },
      ),
    );
  }
}
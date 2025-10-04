// lib/features/n400/presentation/pages/n400_interview_practice_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/n400/domain/entities/personalized_question_entity.dart';
import 'package:citizenship_app/features/n400/presentation/bloc/n400_interview_cubit.dart';
import 'package:citizenship_app/features/n400/presentation/widgets/interview_answer_input.dart';
import 'package:citizenship_app/features/n400/presentation/widgets/vocabulary_card.dart';

class N400InterviewPracticePage extends StatelessWidget {
  final List<PersonalizedQuestionEntity> questions;

  const N400InterviewPracticePage({
    super.key,
    required this.questions,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<N400InterviewCubit>(param1: questions),
      child: const _N400InterviewPracticeView(),
    );
  }
}

class _N400InterviewPracticeView extends StatelessWidget {
  const _N400InterviewPracticeView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<N400InterviewCubit, N400InterviewState>(
      listener: (context, state) {
        if (state.isComplete) {
          _showCompletionDialog(context, state);
        }
      },
      builder: (context, state) {
        final currentQuestion = state.currentQuestion;

        if (currentQuestion == null) {
          return const Scaffold(
            body: Center(child: Text('No hay preguntas disponibles')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Práctica de Entrevista'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: state.progress / 100,
              ),
            ),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Text(
                    '${state.currentQuestionIndex + 1}/${state.questions.length}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tema y dificultad
                Row(
                  children: [
                    Chip(
                      label: Text(currentQuestion.baseQuestion.theme),
                      avatar: const Icon(Icons.topic, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(_getDifficultyLabel(
                        currentQuestion.baseQuestion.difficulty,
                      )),
                      backgroundColor: _getDifficultyColor(
                        currentQuestion.baseQuestion.difficulty,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Pregunta principal
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.record_voice_over, color: Colors.blue),
                            SizedBox(width: 8),
                            Text(
                              'Oficial de USCIS:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          currentQuestion.baseQuestion.mainQuestionEn,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentQuestion.baseQuestion.mainQuestion,
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Input de respuesta
                InterviewAnswerInput(
                  onAnswerSubmitted: (answer) {
                    context.read<N400InterviewCubit>().answerQuestion(answer);
                  },
                  isAnswered: state.status == N400InterviewStatus.answered,
                ),

                // Feedback después de responder
                if (state.status == N400InterviewStatus.answered) ...[
                  const SizedBox(height: 24),
                  _buildFeedback(context, state, currentQuestion),
                ],

                // Vocabulario clave
                if (currentQuestion.baseQuestion.keyVocabulary.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'Vocabulario Clave:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...currentQuestion.baseQuestion.keyVocabulary
                      .map((vocab) => VocabularyCard(vocabulary: vocab)),
                ],

                // Explicación
                const SizedBox(height: 24),
                ExpansionTile(
                  title: const Text('Explicación'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(currentQuestion.baseQuestion.explanationEs),
                          const SizedBox(height: 8),
                          Text(
                            currentQuestion.baseQuestion.explanationEn,
                            style: const TextStyle(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildNavigationBar(context, state),
        );
      },
    );
  }

  Widget _buildFeedback(
    BuildContext context,
    N400InterviewState state,
    PersonalizedQuestionEntity question,
  ) {
    final score = state.lastScore ?? 0;
    final Color scoreColor = score >= 80
        ? Colors.green
        : score >= 60
            ? Colors.orange
            : Colors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Score
        Card(
          color: scoreColor.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  score >= 80
                      ? Icons.check_circle
                      : score >= 60
                          ? Icons.warning
                          : Icons.error,
                  color: scoreColor,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Similitud: ${score.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: scoreColor,
                        ),
                      ),
                      Text(
                        score >= 80
                            ? '¡Excelente respuesta!'
                            : score >= 60
                                ? 'Buena respuesta, puede mejorar'
                                : 'Intente acercarse más a la respuesta ideal',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Respuesta ideal
        const SizedBox(height: 16),
        Card(
          color: Colors.green.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.green),
                    SizedBox(width: 8),
                    Text(
                      'Respuesta Ideal:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  question.personalizedAnswer,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Sugerencias
        if (state.suggestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.tips_and_updates, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Sugerencias:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...state.suggestions.map((suggestion) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• '),
                            Expanded(child: Text(suggestion)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNavigationBar(BuildContext context, N400InterviewState state) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (state.currentQuestionIndex > 0)
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('Anterior'),
                onPressed: () {
                  context.read<N400InterviewCubit>().previousQuestion();
                },
              ),
            ),
          if (state.currentQuestionIndex > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              icon: Icon(
                state.currentQuestionIndex == state.questions.length - 1
                    ? Icons.check
                    : Icons.arrow_forward,
              ),
              label: Text(
                state.currentQuestionIndex == state.questions.length - 1
                    ? 'Finalizar'
                    : 'Siguiente',
              ),
              onPressed: state.status == N400InterviewStatus.answered
                  ? () {
                      context.read<N400InterviewCubit>().nextQuestion();
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog(BuildContext context, N400InterviewState state) {
    final avgScore = state.averageScore;
    final Color scoreColor = avgScore >= 80
        ? Colors.green
        : avgScore >= 60
            ? Colors.orange
            : Colors.red;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.amber, size: 32),
              SizedBox(width: 12),
              Text('¡Práctica Completada!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${avgScore.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: scoreColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Promedio de similitud',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Text(
                'Respondiste ${state.answers.length} de ${state.questions.length} preguntas',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: state.answers.length / state.questions.length,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
              ),
            ],
          ),
          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<N400InterviewCubit>().retryInterview();
              },
              child: const Text('Reintentar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Finalizar'),
            ),
          ],
        );
      },
    );
  }

  String _getDifficultyLabel(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return 'Fácil';
      case 'medium':
        return 'Media';
      case 'hard':
        return 'Difícil';
      default:
        return difficulty;
    }
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green.shade100;
      case 'medium':
        return Colors.orange.shade100;
      case 'hard':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade100;
    }
  }
}
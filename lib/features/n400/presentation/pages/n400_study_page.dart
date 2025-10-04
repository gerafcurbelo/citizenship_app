// lib/features/n400/presentation/pages/n400_study_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/n400/presentation/bloc/n400_study_bloc.dart';
import 'package:citizenship_app/features/n400/presentation/pages/n400_interview_practice_page.dart';
import 'package:citizenship_app/features/n400/presentation/widgets/personalized_question_card.dart';

class N400StudyPage extends StatelessWidget {
  const N400StudyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state as Authenticated;

    return BlocProvider(
      create: (context) => sl<N400StudyBloc>()
        ..add(LoadPersonalizedQuestions(userId: authState.user.uid))
        ..add(LoadThemes()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Preparación N-400'),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilterDialog(context),
            ),
          ],
        ),
        body: BlocBuilder<N400StudyBloc, N400StudyState>(
          builder: (context, state) {
            if (state is N400StudyLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is N400StudyError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Error: ${state.message}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is N400StudyLoaded) {
              if (state.questions.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.info_outline, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          'No hay preguntas disponibles para su perfil',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('Recargar'),
                          onPressed: () {
                            final authState = context.read<AuthBloc>().state as Authenticated;
                            context.read<N400StudyBloc>().add(
                                  LoadPersonalizedQuestions(userId: authState.user.uid),
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  // Header con filtro actual
                  if (state.currentTheme != null || state.currentDifficulty != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.blue.shade50,
                      child: Row(
                        children: [
                          const Icon(Icons.filter_alt, color: Colors.blue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Filtro: ${state.currentTheme ?? 'Todos'} - ${state.currentDifficulty ?? 'Todas'}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              final authState = context.read<AuthBloc>().state as Authenticated;
                              context.read<N400StudyBloc>().add(
                                    LoadPersonalizedQuestions(userId: authState.user.uid),
                                  );
                            },
                          ),
                        ],
                      ),
                    ),

                  // Lista de preguntas agrupadas por tema
                  Expanded(
                    child: ListView(
                      children: state.questionsByTheme.entries.map((entry) {
                        final theme = entry.key;
                        final questions = entry.value;

                        return ExpansionTile(
                          leading: Icon(
                            _getIconForTheme(theme),
                            color: Theme.of(context).primaryColor,
                          ),
                          title: Text(
                            theme,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${questions.length} preguntas'),
                          children: questions.map((pq) {
                            return PersonalizedQuestionCard(
                              question: pq,
                              onTap: () {
                                // Navegar a vista detallada o práctica
                              },
                            );
                          }).toList(),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
        floatingActionButton: BlocBuilder<N400StudyBloc, N400StudyState>(
          builder: (context, state) {
            if (state is N400StudyLoaded && state.questions.isNotEmpty) {
              return FloatingActionButton.extended(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => N400InterviewPracticePage(
                        questions: state.questions,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Iniciar Práctica'),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final bloc = context.read<N400StudyBloc>();
    final state = bloc.state;

    if (state is! N400StudyLoaded) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Filtrar Preguntas'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Por Tema:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Todos'),
                    selected: state.currentTheme == null,
                    onSelected: (_) {
                      bloc.add(const FilterByTheme(null));
                      Navigator.of(dialogContext).pop();
                    },
                  ),
                  ...state.availableThemes.map((theme) {
                    return FilterChip(
                      label: Text(theme),
                      selected: state.currentTheme == theme,
                      onSelected: (_) {
                        bloc.add(FilterByTheme(theme));
                        Navigator.of(dialogContext).pop();
                      },
                    );
                  }),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Por Dificultad:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('Todas'),
                    selected: state.currentDifficulty == null,
                    onSelected: (_) {
                      bloc.add(const FilterByDifficulty(null));
                      Navigator.of(dialogContext).pop();
                    },
                  ),
                  FilterChip(
                    label: const Text('Fácil'),
                    selected: state.currentDifficulty == 'easy',
                    onSelected: (_) {
                      bloc.add(const FilterByDifficulty('easy'));
                      Navigator.of(dialogContext).pop();
                    },
                  ),
                  FilterChip(
                    label: const Text('Media'),
                    selected: state.currentDifficulty == 'medium',
                    onSelected: (_) {
                      bloc.add(const FilterByDifficulty('medium'));
                      Navigator.of(dialogContext).pop();
                    },
                  ),
                  FilterChip(
                    label: const Text('Difícil'),
                    selected: state.currentDifficulty == 'hard',
                    onSelected: (_) {
                      bloc.add(const FilterByDifficulty('hard'));
                      Navigator.of(dialogContext).pop();
                    },
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  IconData _getIconForTheme(String theme) {
    switch (theme.toLowerCase()) {
      case 'hijos':
      case 'children':
        return Icons.family_restroom;
      case 'matrimonio':
      case 'estado civil':
      case 'marital status':
      case 'marriage':
        return Icons.favorite;
      case 'viajes':
      case 'travel':
        return Icons.flight;
      case 'empleo':
      case 'employment':
        return Icons.work;
      case 'direcciones':
      case 'addresses':
        return Icons.home;
      case 'antecedentes':
      case 'background':
        return Icons.assignment;
      case 'elegibilidad':
      case 'eligibility':
        return Icons.check_circle;
      case 'juramento':
      case 'oath':
        return Icons.gavel;
      default:
        return Icons.question_answer;
    }
  }
}
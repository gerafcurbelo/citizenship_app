// lib/features/civics_lessons/presentation/pages/topics_page.dart

import 'package:citizenship_app/features/civics_lessons/presentation/pages/civics_quiz_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/bloc/civics_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/pages/flashcards_page.dart';

class TopicsPage extends StatelessWidget {
  const TopicsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<CivicsBloc>()..add(LoadCivicsQuestions()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Civics Topics'),
        ),
        body: BlocBuilder<CivicsBloc, CivicsState>(
          builder: (context, civicsState) {
            return BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                // Estado de carga
                if (civicsState is CivicsLoading || authState is! Authenticated) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Estado de error
                if (civicsState is CivicsError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading questions',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            civicsState.message,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                            onPressed: () {
                              context.read<CivicsBloc>().add(LoadCivicsQuestions());
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Estado de éxito
                if (civicsState is CivicsLoaded) {
                  final user = authState.user;

                  // Agrupar preguntas por sección y tema
                  final groupedBySection = <String, Set<String>>{};
                  for (var question in civicsState.questions) {
                    if (!groupedBySection.containsKey(question.sectionEn)) {
                      groupedBySection[question.sectionEn] = <String>{};
                    }
                    groupedBySection[question.sectionEn]!.add(question.topicEn);
                  }

                  final sections = groupedBySection.keys.toList();

                  if (sections.isEmpty) {
                    return const Center(
                      child: Text('No topics available'),
                    );
                  }

                  return ListView.builder(
                    itemCount: sections.length,
                    itemBuilder: (context, index) {
                      final section = sections[index];
                      final topics = groupedBySection[section]!.toList();

                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Encabezado de sección
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                                horizontal: 16.0,
                              ),
                              child: Text(
                                section,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigo,
                                ),
                              ),
                            ),
                            // Lista de temas
                            ...topics.map((topic) {
                              final isCompleted =
                                  user.completedTopics.contains(topic);
                              final initialProgress =
                                  user.studyProgress[topic] ?? -1;
                              final questionsForTopic = civicsState.questions
                                  .where((q) => q.topicEn == topic)
                                  .toList();
                              final totalQuestions = questionsForTopic.length;
                              final progressPercentage = totalQuestions > 0
                                  ? ((initialProgress + 1) / totalQuestions * 100)
                                      .clamp(0, 100)
                                      .toInt()
                                  : 0;

                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                  vertical: 4.0,
                                ),
                                child: ListTile(
                                  title: Text(topic),
                                  subtitle: isCompleted
                                      ? Row(
                                          children: [
                                            const Icon(
                                              Icons.check_circle,
                                              size: 16,
                                              color: Colors.green,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Completed',
                                              style: TextStyle(
                                                color: Colors.green[700],
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        )
                                      : progressPercentage > 0
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const SizedBox(height: 4),
                                                LinearProgressIndicator(
                                                  value: progressPercentage / 100,
                                                  backgroundColor:
                                                      Colors.grey[300],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '$progressPercentage% complete',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall,
                                                ),
                                              ],
                                            )
                                          : null,
                                  trailing: isCompleted
                                      ? ElevatedButton.icon(
                                          icon: const Icon(Icons.quiz, size: 18),
                                          label: const Text('Quiz'),
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) => CivicsQuizPage(
                                                  questions: questionsForTopic,
                                                  topic: topic,
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      : const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                        ),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => FlashcardsPage(
                                          topic: topic,
                                          questions: questionsForTopic,
                                          initialProgress: initialProgress,
                                        ),
                                      ),
                                    ).then((_) {
                                      // Refrescar perfil al volver
                                      context
                                          .read<AuthBloc>()
                                          .add(RefreshUserProfile());
                                    });
                                  },
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  );
                }

                return const Center(
                  child: Text('Please load the questions.'),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
// lib/features/civics_lessons/presentation/pages/topics_page.dart

import 'package:citizenship_app/features/civics_lessons/presentation/pages/civics_quiz_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/auth/domain/entities/user_entity.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/bloc/civics_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/pages/flashcards_page.dart';

/// ✅ MEJORADO: Elimina refresh innecesario, usa datos ya en AuthBloc
class TopicsPage extends StatefulWidget {
  const TopicsPage({super.key});

  @override
  State<TopicsPage> createState() => _TopicsPageState();
}

class _TopicsPageState extends State<TopicsPage> {
  @override
  void initState() {
    super.initState();
    
    // ❌ ELIMINADO: Este refresh es innecesario
    // El perfil del usuario ya está en AuthBloc.state
    // Solo se debe refrescar cuando:
    // 1. El usuario completa una flashcard (desde FlashcardCubit)
    // 2. El usuario completa un quiz (desde QuizCubit)
    // 3. Después de actualizar datos personales
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Obtener el estado del usuario DIRECTAMENTE (ya está cargado)
    final authState = context.read<AuthBloc>().state;
    final userStateCode = authState is Authenticated ? authState.user.stateCode : null;

    return BlocProvider(
      create: (context) => sl<CivicsBloc>()
        ..add(LoadCivicsQuestions(
          userStateCode: userStateCode, // ✅ Pasar state code del usuario
          language: 'en',
        )),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Civics Topics'),
          // ✅ NUEVO: Botón para forzar refresh si es necesario
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Reload questions',
              onPressed: () {
                final currentAuthState = context.read<AuthBloc>().state;
                final stateCode = currentAuthState is Authenticated 
                    ? currentAuthState.user.stateCode 
                    : null;
                
                // Recargar preguntas
                context.read<CivicsBloc>().add(
                  LoadCivicsQuestions(
                    userStateCode: stateCode,
                    language: 'en',
                  ),
                );
              },
            ),
          ],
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
                  return _buildErrorView(context, civicsState.message);
                }

                // Estado de éxito
                if (civicsState is CivicsLoaded) {
                  return _buildTopicsList(context, civicsState, authState.user);
                }

                return const Center(child: CircularProgressIndicator());
              },
            );
          },
        ),
      ),
    );
  }

  /// ✅ NUEVO: Vista de error extraída
  Widget _buildErrorView(BuildContext context, String message) {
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
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              onPressed: () {
                final currentAuthState = context.read<AuthBloc>().state;
                final stateCode = currentAuthState is Authenticated 
                    ? currentAuthState.user.stateCode 
                    : null;
                
                context.read<CivicsBloc>().add(
                  LoadCivicsQuestions(
                    userStateCode: stateCode,
                    language: 'en',
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ NUEVO: Vista de temas extraída
  Widget _buildTopicsList(
    BuildContext context,
    CivicsLoaded state,
    UserEntity user, // ✅ Tipo correcto
  ) {
    // Agrupar preguntas por sección y tema
    final groupedBySection = <String, Set<String>>{};
    for (var question in state.questions) {
      if (!groupedBySection.containsKey(question.sectionEn)) {
        groupedBySection[question.sectionEn] = <String>{};
      }
      groupedBySection[question.sectionEn]!.add(question.topicEn);
    }

    final sections = groupedBySection.keys.toList();

    if (sections.isEmpty) {
      return const Center(child: Text('No topics available'));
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
              _buildSectionHeader(context, section),
              
              // Lista de temas
              ...topics.map((topic) => _buildTopicTile(
                context,
                topic,
                state.questions, // ✅ Ya es List<QuestionEntity>
                user,
              )),
            ],
          ),
        );
      },
    );
  }

  /// ✅ NUEVO: Encabezado de sección extraído
  Widget _buildSectionHeader(BuildContext context, String section) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Text(
        section,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.indigo,
        ),
      ),
    );
  }

  /// ✅ CORREGIDO: Tipos específicos en lugar de dynamic
  Widget _buildTopicTile(
    BuildContext context,
    String topic,
    List<QuestionEntity> allQuestions, // ✅ Tipo correcto
    UserEntity user, // ✅ Tipo correcto
  ) {
    final isCompleted = user.completedTopics.contains(topic);
    final initialProgress = user.studyProgress[topic] ?? 0;

    // Filtrar preguntas por tema
    final topicQuestions = allQuestions
        .where((q) => q.topicEn == topic)
        .toList();

    // Verificar si todas las respuestas han sido vistas
    final allAnswersViewed = initialProgress >= topicQuestions.length - 1;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isCompleted ? Colors.green : Colors.grey.shade300,
          child: Icon(
            isCompleted ? Icons.check : Icons.book_outlined,
            color: isCompleted ? Colors.white : Colors.grey.shade600,
          ),
        ),
        title: Text(topic),
        subtitle: _buildTopicSubtitle(
          context,
          topicQuestions,
          initialProgress,
          allAnswersViewed,
          topic,
        ),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          // ✅ Navegar a flashcards
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FlashcardsPage(
                questions: topicQuestions,
                topic: topic,
                initialProgress: initialProgress,
              ),
            ),
          ).then((_) {
            // ✅ MEJORADO: Solo refrescar si vuelve de flashcards
            // (el refresh ya se hace automáticamente desde FlashcardCubit)
            // No necesitamos hacer nada aquí
          });
        },
      ),
    );
  }

  /// ✅ NUEVO: Subtitle del tema extraído
  Widget _buildTopicSubtitle(
    BuildContext context,
    List<QuestionEntity> topicQuestions, // ✅ Tipo correcto
    int initialProgress,
    bool allAnswersViewed,
    String topic,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${topicQuestions.length} questions • Progress: $initialProgress/${topicQuestions.length}',
        ),
        
        // Mostrar botón de quiz si completó el tema
        if (allAnswersViewed)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.school, size: 18),
              label: const Text('Take Quiz'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CivicsQuizPage(
                      questions: topicQuestions,
                      topic: topic,
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
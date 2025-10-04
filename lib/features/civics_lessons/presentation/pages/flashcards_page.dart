// lib/features/civics_lessons/presentation/pages/flashcards_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/bloc/flashcard_cubit.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/widgets/flashcard_widget.dart';

class FlashcardsPage extends StatelessWidget {
  final String topic;
  final List<QuestionEntity> questions;
  final int initialProgress;

  const FlashcardsPage({
    super.key,
    required this.topic,
    required this.questions,
    required this.initialProgress,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<FlashcardCubit>(param1: {
        'topic': topic,
        'questions': questions,
        'initialProgress': initialProgress,
      }),
      child: const _FlashcardsView(),
    );
  }
}

class _FlashcardsView extends StatefulWidget {
  const _FlashcardsView();

  @override
  State<_FlashcardsView> createState() => _FlashcardsViewState();
}

class _FlashcardsViewState extends State<_FlashcardsView> {
  late final PageController _pageController;
  AudioPlayer? _audioPlayer; // 🔧 Nullable para poder null-ificar
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    
    // 🔧 FIX: Inicializar PageController con el índice actual del progreso
    final cubit = context.read<FlashcardCubit>();
    final initialIndex = cubit.state.currentPageIndex;
    
    _pageController = PageController(initialPage: initialIndex);
    _audioPlayer = AudioPlayer();

    // Reproducir audio después de que el widget se renderice
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed && _audioPlayer != null) {
        _playAudioForPage(initialIndex);
      }
    });
  }

  Future<void> _playAudioForPage(int pageIndex) async {
    // 🔧 FIX: Verificar que no estamos disposed
    if (_isDisposed || _audioPlayer == null) return;

    final cubit = context.read<FlashcardCubit>();
    if (pageIndex >= cubit.state.questions.length) return;

    try {
      final question = cubit.state.questions[pageIndex];
      final url = await FirebaseStorage.instance
          .ref(question.audioUrlEn)
          .getDownloadURL();

      // 🔧 FIX: Verificar mounted antes de cada operación async
      if (!mounted || _isDisposed || _audioPlayer == null) return;

      final fileInfo = await DefaultCacheManager().getFileFromCache(url);

      if (fileInfo != null && mounted && !_isDisposed && _audioPlayer != null) {
        // 🔧 FIX: Detener cualquier audio anterior antes de iniciar nuevo
        await _audioPlayer!.stop();
        await _audioPlayer!.setFilePath(fileInfo.file.path);
        
        if (!_isDisposed && _audioPlayer != null) {
          _audioPlayer!.play();
        }
      }
    } catch (e) {
      debugPrint("Error playing audio: $e");
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    
    // 🔧 FIX DEFINITIVO: Primero null-ificamos para prevenir nuevos usos
    final player = _audioPlayer;
    _audioPlayer = null;
    
    // Luego liberamos de forma segura
    if (player != null) {
      player.stop().catchError((e) {
        debugPrint('Error stopping audio: $e');
      }).whenComplete(() {
        player.dispose();
      });
    }
    
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlashcardCubit, FlashcardState>(
      listener: (context, state) {
        if (state.showForceFlipPopup) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text(
                  'Please flip the card to see the answer before continuing.',
                ),
                backgroundColor: Colors.amber,
                duration: Duration(seconds: 2),
              ),
            );
        }

        // 🔧 FIX: Solo animar si el controlador tiene clientes y el índice cambió
        if (_pageController.hasClients && !_isDisposed) {
          final currentPage = _pageController.page?.round() ?? 0;
          if (currentPage != state.currentPageIndex) {
            _pageController.animateToPage(
              state.currentPageIndex,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.select(
            (FlashcardCubit cubit) => cubit.state.topic,
          )),
        ),
        body: BlocBuilder<FlashcardCubit, FlashcardState>(
          builder: (context, state) {
            if (state.questions.isEmpty) {
              return const Center(
                child: Text('No questions for this topic.'),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      context.read<FlashcardCubit>().pageChanged(index);
                      
                      // 🔧 FIX: Solo reproducir si no estamos disposed
                      if (!_isDisposed && _audioPlayer != null) {
                        _playAudioForPage(index);
                      }
                    },
                    itemCount: state.questions.length,
                    itemBuilder: (context, index) {
                      return FlashcardWidget(
                        question: state.questions[index],
                        cardIndex: index,
                        onPlayAudio: () {
                          if (!_isDisposed && _audioPlayer != null) {
                            _playAudioForPage(index);
                          }
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    '${state.currentPageIndex + 1} / ${state.questions.length}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
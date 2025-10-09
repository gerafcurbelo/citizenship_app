import 'dart:io'; // ✅ NUEVO: Para File.exists()
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/core/services/logger_service.dart';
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

/// ✅ OPTIMIZADO: Gestión de audio con precarga inteligente y manejo robusto
class _FlashcardsViewState extends State<_FlashcardsView> {
  // Controllers
  late final PageController _pageController;
  AudioPlayer? _audioPlayer;
  
  // Estado de ciclo de vida
  bool _isDisposed = false;
  
  // Estado de audio
  int _currentLoadedIndex = -1;
  bool _isPlayingAudio = false;
  bool _isLoadingAudio = false;
  
  // Caché de audios
  final Map<int, String> _cachedAudioPaths = {};
  bool _isPrecaching = false;
  
  // ✅ NUEVO: Configuración de precarga inteligente
  static const int _precacheWindowSize = 5; // Precargar solo los próximos 5
  static const int _maxConcurrentDownloads = 2; // Máximo 2 descargas simultáneas
  int _currentPrecacheIndex = 0;

  // ✅ NUEVO: Logger helper
  LoggerService get _logger => sl<LoggerService>();

  @override
  void initState() {
    super.initState();
    
    final cubit = context.read<FlashcardCubit>();
    final initialIndex = cubit.state.currentPageIndex;
    
    _pageController = PageController(initialPage: initialIndex);
    _initializeAudioPlayer();
    
    // Iniciar precarga inteligente desde la página actual
    _startIntelligentPrecaching(initialIndex);

    // Reproducir audio inicial después de que se construya el widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed && mounted) {
        _playAudioForPage(initialIndex);
      }
    });
  }

  /// ✅ MEJORADO: Inicialización con manejo de errores
  void _initializeAudioPlayer() {
    try {
      _audioPlayer = AudioPlayer();
      _audioPlayer!.setLoopMode(LoopMode.off);
      
      // Escuchar estado del reproductor
      _audioPlayer!.playerStateStream.listen((state) {
        if (!mounted || _isDisposed) return;
        
        setState(() {
          _isPlayingAudio = state.playing;
        });
        
        if (state.processingState == ProcessingState.completed) {
          _logger.logInfo('🎵 Audio playback completed');
          if (mounted) {
            setState(() => _isPlayingAudio = false);
          }
        }
      });
      
      _logger.logInfo('✅ Audio player initialized');
    } catch (e, stackTrace) {
      _logger.logError('Failed to initialize audio player', 
        error: e, 
        stackTrace: stackTrace
      );
    }
  }

  /// ✅ NUEVO: Sistema de precarga inteligente
  /// Solo precarga los próximos N audios desde la posición actual
  Future<void> _startIntelligentPrecaching(int startIndex) async {
    if (_isPrecaching) return;
    _isPrecaching = true;
    _currentPrecacheIndex = startIndex;

    final cubit = context.read<FlashcardCubit>();
    final questions = cubit.state.questions;

    _logger.logInfo('🔄 Starting intelligent audio precaching', data: {
      'startIndex': startIndex,
      'window': _precacheWindowSize,
      'totalQuestions': questions.length,
    });

    // Precargar en ventana deslizante
    await _precacheWindow(startIndex, questions);
  }

  /// ✅ NUEVO: Precarga una ventana de audios
  Future<void> _precacheWindow(int centerIndex, List<QuestionEntity> questions) async {
    final startIndex = centerIndex;
    final endIndex = (centerIndex + _precacheWindowSize).clamp(0, questions.length);

    final futures = <Future>[];
    
    for (int i = startIndex; i < endIndex; i++) {
      if (_isDisposed || !mounted) break;
      
      // No precargar si ya está cacheado
      if (_cachedAudioPaths.containsKey(i)) continue;

      futures.add(_downloadAndCacheAudio(i, questions[i]));
      
      // Limitar descargas concurrentes
      if (futures.length >= _maxConcurrentDownloads) {
        await Future.wait(futures);
        futures.clear();
      }
    }

    // Completar descargas restantes
    if (futures.isNotEmpty) {
      await Future.wait(futures);
    }

    if (!_isDisposed && mounted) {
      _logger.logInfo('✅ Precache window completed', data: {
        'cached': _cachedAudioPaths.length,
        'total': questions.length,
      });
    }
  }

  /// ✅ NUEVO: Descarga y cachea un audio individual
  Future<void> _downloadAndCacheAudio(int index, QuestionEntity question) async {
    try {
      // Obtener URL de descarga
      final url = await FirebaseStorage.instance
          .ref(question.audioUrlEn)
          .getDownloadURL();

      if (_isDisposed || !mounted) return;

      // Descargar y cachear con verificación
      final fileInfo = await DefaultCacheManager().downloadFile(url);
      
      if (_isDisposed || !mounted) return;

      // ✅ NUEVO: Verificar que el archivo realmente existe
      if (await fileInfo.file.exists()) {
        _cachedAudioPaths[index] = fileInfo.file.path;
        debugPrint('✅ Cached audio $index/${context.read<FlashcardCubit>().state.questions.length}');
      } else {
        debugPrint('⚠️ Downloaded file does not exist: ${fileInfo.file.path}');
      }
    } catch (e) {
      _logger.logWarning('Failed to cache audio', 
        data: {'index': index, 'error': e.toString()}
      );
    }
  }

  /// ✅ MEJORADO: Reproducción de audio con manejo robusto de estado
  Future<void> _playAudioForPage(int pageIndex) async {
    // Verificaciones de seguridad
    if (_isDisposed || !mounted || _audioPlayer == null) {
      debugPrint('⚠️ Cannot play audio: disposed=$_isDisposed, mounted=$mounted, player=${_audioPlayer != null}');
      return;
    }

    // Verificar índice válido
    final cubit = context.read<FlashcardCubit>();
    if (pageIndex >= cubit.state.questions.length) return;

    // Si ya está reproduciendo este audio, no hacer nada
    if (_currentLoadedIndex == pageIndex && _isPlayingAudio) {
      debugPrint('ℹ️ Audio $pageIndex already playing');
      return;
    }

    // Prevenir llamadas concurrentes
    if (_isLoadingAudio) {
      debugPrint('⚠️ Audio loading in progress, skipping...');
      return;
    }

    _isLoadingAudio = true;

    try {
      // Detener audio actual si es diferente
      if (_currentLoadedIndex != pageIndex && _isPlayingAudio) {
        debugPrint('🛑 Stopping previous audio (index: $_currentLoadedIndex)');
        await _audioPlayer!.stop();
      }

      if (_isDisposed || !mounted) return;

      // Obtener ruta del audio (cacheado o descargar)
      String? audioPath = _cachedAudioPaths[pageIndex];

      if (audioPath == null) {
        debugPrint('⬇️ Audio not cached, downloading for index $pageIndex');
        final question = cubit.state.questions[pageIndex];
        
        final url = await FirebaseStorage.instance
            .ref(question.audioUrlEn)
            .getDownloadURL();

        if (_isDisposed || !mounted) return;

        // Intentar obtener de caché local primero
        var fileInfo = await DefaultCacheManager().getFileFromCache(url);
        
        if (fileInfo != null) {
          audioPath = fileInfo.file.path;
        } else {
          // Descargar si no existe en caché
          final downloadedFile = await DefaultCacheManager().downloadFile(url);
          audioPath = downloadedFile.file.path;
        }

        if (_isDisposed || !mounted) return;

        // ✅ CRÍTICO: Verificar que el archivo existe antes de guardar el path
        final file = File(audioPath);
        if (!await file.exists()) {
          debugPrint('⚠️ Audio file does not exist: $audioPath');
          _logger.logWarning('Audio file missing after download', 
            data: {'pageIndex': pageIndex, 'path': audioPath}
          );
          return; // Salir, no intentar reproducir
        }

        // Guardar en caché solo si el archivo existe
        _cachedAudioPaths[pageIndex] = audioPath;
      } else {
        // ✅ CRÍTICO: Verificar que el archivo cacheado todavía existe
        final file = File(audioPath);
        if (!await file.exists()) {
          debugPrint('⚠️ Cached audio file no longer exists: $audioPath');
          _logger.logWarning('Cached audio file missing', 
            data: {'pageIndex': pageIndex, 'path': audioPath}
          );
          
          // Limpiar caché inválido e intentar re-descargar
          _cachedAudioPaths.remove(pageIndex);
          
          // Intentar re-descargar
          final question = cubit.state.questions[pageIndex];
          final url = await FirebaseStorage.instance
              .ref(question.audioUrlEn)
              .getDownloadURL();
          
          if (_isDisposed || !mounted) return;
          
          final downloadedFile = await DefaultCacheManager().downloadFile(url);
          audioPath = downloadedFile.file.path;
          
          // Verificar nuevamente
          final newFile = File(audioPath);
          if (!await newFile.exists()) {
            debugPrint('⚠️ Re-download failed, file still missing');
            return; // Salir, no hay archivo
          }
          
          _cachedAudioPaths[pageIndex] = audioPath;
        }
      }

      if (_isDisposed || !mounted || _audioPlayer == null) return;

      // Cargar audio si es diferente al actual
      if (_currentLoadedIndex != pageIndex) {
        debugPrint('🎵 Loading audio for index $pageIndex');
        await _audioPlayer!.setFilePath(audioPath);
        _currentLoadedIndex = pageIndex;
      }
      
      if (_isDisposed || !mounted || _audioPlayer == null) return;

      // Reproducir
      debugPrint('▶️ Playing audio for index $pageIndex');
      await _audioPlayer!.play();

      // Trigger precache para próxima ventana
      _precacheNextWindow(pageIndex, cubit.state.questions);

    } catch (e, stackTrace) {
      _logger.logError('Error playing audio', 
        error: e, 
        stackTrace: stackTrace,
        data: {'pageIndex': pageIndex}
      );
      
      // Reset estado en caso de error
      _currentLoadedIndex = -1;
    } finally {
      if (mounted) {
        _isLoadingAudio = false;
      }
    }
  }

  /// ✅ NUEVO: Precarga ventana siguiente cuando el usuario avanza
  void _precacheNextWindow(int currentIndex, List<QuestionEntity> questions) {
    // Solo precargar si nos movimos significativamente (3+ tarjetas)
    if (currentIndex > _currentPrecacheIndex + 2) {
      _currentPrecacheIndex = currentIndex;
      _precacheWindow(currentIndex, questions);
    }
  }

  /// ✅ MEJORADO: Dispose seguro con orden correcto
  @override
  void dispose() {
    debugPrint('🔄 Disposing FlashcardsPage...');
    
    // 1. Marcar como disposed PRIMERO (evita nuevas operaciones)
    _isDisposed = true;
    
    // 2. Cancelar precaching
    _isPrecaching = false;
    
    // 3. Dispose PageController (sincrónico)
    _pageController.dispose();
    
    // 4. Dispose AudioPlayer (asíncrono, en microtask)
    final player = _audioPlayer;
    _audioPlayer = null;
    _currentLoadedIndex = -1;
    _isPlayingAudio = false;
    _isLoadingAudio = false;
    
    if (player != null) {
      // Usar scheduleMicrotask para no bloquear dispose
      Future.microtask(() async {
        try {
          if (player.playing) {
            await player.stop();
          }
          await player.dispose();
          debugPrint('✅ Audio player disposed successfully');
        } catch (e) {
          debugPrint('⚠️ Error disposing audio player: $e');
        }
      });
    }
    
    // 5. Limpiar caché de paths (el GC lo hará eventualmente)
    _cachedAudioPaths.clear();
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<FlashcardCubit, FlashcardState>(
      listener: (context, state) {
        // Mostrar popup de "flip card" si es necesario
        if (state.showForceFlipPopup) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Please flip the card to see the answer before continuing.'),
                backgroundColor: Colors.amber,
                duration: Duration(seconds: 2),
              ),
            );
          
          // ✅ CRÍTICO: Volver a la página correcta SIN reproducir audio
          if (_pageController.hasClients && !_isDisposed) {
            final currentPage = _pageController.page?.round() ?? 0;
            
            if (currentPage != state.currentPageIndex) {
              // Volver a la página bloqueada sin animación
              _pageController.jumpToPage(state.currentPageIndex);
            }
          }
          
          return; // Salir sin reproducir audio
        }

        // Sincronizar PageController con estado (solo si NO hay popup)
        if (_pageController.hasClients && !_isDisposed) {
          final currentPage = _pageController.page?.round() ?? 0;
          
          if (currentPage != state.currentPageIndex) {
            // ✅ NUEVO: Reproducir audio cuando cambia la página permitida
            if (!_isDisposed && mounted && state.currentPageIndex != _currentLoadedIndex) {
              _playAudioForPage(state.currentPageIndex);
            }
            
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
          title: BlocBuilder<FlashcardCubit, FlashcardState>(
            builder: (context, state) => Text(state.topic),
          ),
          actions: [
            // ✅ NUEVO: Indicador de caché de audio
            BlocBuilder<FlashcardCubit, FlashcardState>(
              builder: (context, state) {
                final cachedCount = _cachedAudioPaths.length;
                final totalCount = state.questions.length;
                final percentage = totalCount > 0 
                    ? (cachedCount / totalCount * 100).round() 
                    : 0;
                
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: Center(
                    child: Row(
                      children: [
                        Icon(
                          Icons.cloud_download,
                          size: 16,
                          color: percentage == 100 ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$percentage%',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<FlashcardCubit, FlashcardState>(
          builder: (context, state) {
            if (state.questions.isEmpty) {
              return const Center(child: Text('No questions for this topic.'));
            }

            return Column(
              children: [
                // PageView de flashcards
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      final cubit = context.read<FlashcardCubit>();
                      
                      // ✅ SIMPLE: Solo notificar al cubit
                      // El cubit decidirá si bloquear o no
                      cubit.pageChanged(index);
                      
                      // ✅ NO reproducir audio aquí
                      // Se reproducirá desde el BlocListener cuando sea permitido
                    },
                    itemCount: state.questions.length,
                    itemBuilder: (context, index) {
                      return FlashcardWidget(
                        question: state.questions[index],
                        cardIndex: index,
                        onPlayAudio: () {
                          // Reproducir audio cuando se presiona el botón
                          if (!_isDisposed && mounted && !_isLoadingAudio) {
                            if (_currentLoadedIndex == index && _isPlayingAudio) {
                              // Si ya está reproduciendo, pausar
                              _audioPlayer?.pause();
                            } else {
                              // Si no está reproduciendo o es diferente, reproducir
                              _playAudioForPage(index);
                            }
                          }
                        },
                      );
                    },
                  ),
                ),
                
                // ✅ MEJORADO: Indicadores de progreso y audio
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Contador de tarjetas
                      Text(
                        '${state.currentPageIndex + 1} / ${state.questions.length}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      
                      const SizedBox(height: 8),
                      
                      // ✅ NUEVO: Indicador de estado de audio
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isPlayingAudio 
                                ? Icons.volume_up 
                                : _isLoadingAudio 
                                    ? Icons.downloading 
                                    : Icons.volume_off,
                            size: 16,
                            color: _isPlayingAudio 
                                ? Colors.blue 
                                : _isLoadingAudio 
                                    ? Colors.orange 
                                    : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isPlayingAudio 
                                ? 'Playing audio...' 
                                : _isLoadingAudio 
                                    ? 'Loading audio...' 
                                    : 'Tap speaker to play',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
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
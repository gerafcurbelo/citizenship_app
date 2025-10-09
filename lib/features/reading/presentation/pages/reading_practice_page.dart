// lib/features/reading/presentation/pages/reading_practice_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'package:citizenship_app/core/services/service_locator.dart';
import 'package:citizenship_app/features/reading/presentation/bloc/reading_practice_cubit.dart';
import 'package:citizenship_app/features/quiz/domain/entities/evaluation.dart';

class ReadingPracticePage extends StatelessWidget {
  const ReadingPracticePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ReadingPracticeCubit>()..loadSentences(),
      child: const _ReadingPracticeView(),
    );
  }
}

class _ReadingPracticeView extends StatefulWidget {
  const _ReadingPracticeView();

  @override
  State<_ReadingPracticeView> createState() => _ReadingPracticeViewState();
}

class _ReadingPracticeViewState extends State<_ReadingPracticeView> {
  // Controladores para audio y voz
  AudioPlayer? _audioPlayer;
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _spokenText = '';

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initSpeech();
  }

  @override
  void dispose() {
    _audioPlayer?.dispose();
    _audioPlayer = null;
    _speechToText.cancel();
    super.dispose();
  }

  /// Inicializa el reconocimiento de voz (adaptado de tu SpokenAnswerExercise)
  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    if (mounted) setState(() {});
  }

  /// Comienza a escuchar al usuario
  void _startListening() async {
    if (!_speechEnabled) return;
    setState(() => _spokenText = '');
    await _speechToText.listen(onResult: (result) {
      if (mounted) setState(() => _spokenText = result.recognizedWords);
    });
  }

  /// Deja de escuchar
  void _stopListening() async {
    await _speechToText.stop();
    if (mounted) setState(() {});
  }

  /// Reproduce el audio de la oración (adaptado de tu FlashcardsPage)
  Future<void> _playAudio(String audioUrl) async {
    if (_audioPlayer == null) return;
    try {
      final url = await FirebaseStorage.instance.ref(audioUrl).getDownloadURL();
      final fileInfo = await DefaultCacheManager().getFileFromCache(url);
      
      if (fileInfo != null && mounted) {
        await _audioPlayer!.stop();
        await _audioPlayer!.setFilePath(fileInfo.file.path);
        _audioPlayer!.play();
      }
    } catch (e) {
      debugPrint("Error playing audio: $e");
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Audio file not found.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading Practice'),
      ),
      body: BlocBuilder<ReadingPracticeCubit, ReadingPracticeState>(
        builder: (context, state) {
          // --- Estados de Carga y Error ---
          if (state.status == ReadingStatus.loading || state.status == ReadingStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == ReadingStatus.error) {
            return Center(child: Text('Error: ${state.errorMessage}'));
          }

          final sentence = state.currentSentence;
          if (sentence == null) {
            return const Center(child: Text('Congratulations! You finished all sentences.'));
          }

          final bool isEvaluating = state.status == ReadingStatus.evaluating;
          final bool hasResult = state.feedback != null;

          // --- UI Principal ---
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. La oración a leer
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      sentence.text,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ),
                
                // 2. El área de respuesta y feedback
                Column(
                  children: [
                    if (hasResult)
                      _buildFeedbackCard(state.evaluation, state.feedback!)
                    else
                      Text(
                        _spokenText.isNotEmpty ? '"$_spokenText"' : 'Your reading will appear here...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 18,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[600]),
                      ),
                  ],
                ),

                // 3. Los botones de acción
                if (isEvaluating)
                  const Center(child: CircularProgressIndicator())
                else if (hasResult)
                  ElevatedButton.icon(
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next Sentence'),
                    onPressed: () {
                      setState(() => _spokenText = ''); // Limpia el texto para la siguiente
                      context.read<ReadingPracticeCubit>().nextSentence();
                    },
                  )
                else
                  _buildActionButtons(context),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Construye la fila de botones de acción
  Widget _buildActionButtons(BuildContext context) {
    final bool isListening = _speechToText.isListening;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        // Botón de Escuchar
        IconButton(
          icon: const Icon(Icons.volume_up),
          iconSize: 40,
          tooltip: 'Listen to sentence',
          onPressed: () {
            final sentence = context.read<ReadingPracticeCubit>().state.currentSentence;
            if (sentence != null) _playAudio(sentence.audioUrl);
          },
        ),
        
        // Botón de Grabar/Detener
        FloatingActionButton(
          onPressed: isListening ? _stopListening : _startListening,
          tooltip: isListening ? 'Stop' : 'Record',
          backgroundColor: isListening ? Colors.red : Theme.of(context).primaryColor,
          child: Icon(isListening ? Icons.stop : Icons.mic),
        ),

        // Botón de Enviar
        IconButton(
          icon: const Icon(Icons.send),
          iconSize: 40,
          tooltip: 'Submit answer',
          onPressed: _spokenText.isNotEmpty && !isListening
              ? () => context.read<ReadingPracticeCubit>().submitReadingAttempt(_spokenText)
              : null,
        ),
      ],
    );
  }

  /// Construye la tarjeta de feedback
  Widget _buildFeedbackCard(Evaluation evaluation, String feedback) {
    Color cardColor;
    Color textColor;
    IconData icon;

    switch (evaluation) {
      case Evaluation.correct:
        cardColor = Colors.green.shade50;
        textColor = Colors.green.shade800;
        icon = Icons.check_circle;
        break;
      case Evaluation.partiallyCorrect:
        cardColor = Colors.amber.shade50;
        textColor = Colors.amber.shade900;
        icon = Icons.info;
        break;
      case Evaluation.incorrect:
        cardColor = Colors.red.shade50;
        textColor = Colors.red.shade800;
        icon = Icons.cancel;
        break;
      default:
        cardColor = Colors.grey.shade100;
        textColor = Colors.grey.shade800;
        icon = Icons.help_outline;
    }

    return Card(
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                feedback,
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// lib/features/quiz/presentation/widgets/spoken_answer_exercise.dart
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:citizenship_app/features/quiz/domain/entities/evaluation.dart';

class SpokenAnswerExercise extends StatefulWidget {
  final String questionTextEn;
  final String questionTextEs;
  final Function(String answer) onAnswered;
  
  // 👇 NEW PROPERTIES to receive feedback from the Cubit
  final bool isAnswered;
  final Evaluation evaluation;
  final String? feedback;

  const SpokenAnswerExercise({
    super.key,
    required this.questionTextEn,
    required this.questionTextEs,
    required this.onAnswered,
    required this.isAnswered,
    this.evaluation = Evaluation.none,
    this.feedback,
  });

  @override
  State<SpokenAnswerExercise> createState() => _SpokenAnswerExerciseState();
}

class _SpokenAnswerExerciseState extends State<SpokenAnswerExercise> {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';

  @override
  void initState() {
    super.initState();
    if (!_speechEnabled) {
      _initSpeech();
    }
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize();
    if (mounted) setState(() {});
  }

  void _startListening() async {
    setState(() => _lastWords = ''); // Clear previous text
    await _speechToText.listen(onResult: _onSpeechResult);
  }

  void _stopListening() async {
    await _speechToText.stop();
    if (mounted) setState(() {});
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (mounted) {
      setState(() {
        _lastWords = result.recognizedWords;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isListening = _speechToText.isListening;
    final bool canSubmit = _lastWords.isNotEmpty && !isListening;

    // Logic to choose feedback colors
    Color? cardColor;
    Color? textColor;
    switch (widget.evaluation) {
      case Evaluation.correct:
        cardColor = Colors.green.shade50;
        textColor = Colors.green.shade800;
        break;
      case Evaluation.partiallyCorrect:
        cardColor = Colors.amber.shade50;
        textColor = Colors.amber.shade900;
        break;
      case Evaluation.incorrect:
        cardColor = Colors.red.shade50;
        textColor = Colors.red.shade800;
        break;
      case Evaluation.none:
        break;
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.questionTextEn, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(widget.questionTextEs, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontStyle: FontStyle.italic)),
          
          Expanded(
            child: Center(
              child: Text(
                _lastWords.isNotEmpty
                    ? _lastWords
                    : isListening
                        ? 'Listening...'
                        : _speechEnabled
                            ? 'Tap the microphone to start speaking...'
                            : 'Speech not available.',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          
          // 👇 NEW: Feedback card section
          if (widget.isAnswered && widget.feedback != null)
            Card(
              color: cardColor,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  widget.feedback!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                ),
              ),
            ),

          // Show microphone and submit button only if not answered yet
          if (!widget.isAnswered)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FloatingActionButton(
                    onPressed: isListening ? _stopListening : _startListening,
                    tooltip: 'Listen',
                    backgroundColor: isListening ? Colors.red : Theme.of(context).primaryColor,
                    child: Icon(isListening ? Icons.mic_off : Icons.mic),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: canSubmit ? () => widget.onAnswered(_lastWords) : null,
                    child: const Text('Submit Answer'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
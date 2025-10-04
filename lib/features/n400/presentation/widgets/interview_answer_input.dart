// lib/features/n400/presentation/widgets/interview_answer_input.dart

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class InterviewAnswerInput extends StatefulWidget {
  final Function(String) onAnswerSubmitted;
  final bool isAnswered;

  const InterviewAnswerInput({
    super.key,
    required this.onAnswerSubmitted,
    required this.isAnswered,
  });

  @override
  State<InterviewAnswerInput> createState() => _InterviewAnswerInputState();
}

class _InterviewAnswerInputState extends State<InterviewAnswerInput> {
  final TextEditingController _controller = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onError: (error) {
        debugPrint('Speech recognition error: $error');
        setState(() => _isListening = false);
      },
      onStatus: (status) {
        debugPrint('Speech recognition status: $status');
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
    );
    setState(() {});
  }

  void _startListening() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reconocimiento de voz no disponible'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isListening = true);

    await _speech.listen(
      onResult: (result) {
        setState(() {
          _controller.text = result.recognizedWords;
        });
      },
      localeId: 'en_US', // Reconocimiento en inglés
    );
  }

  void _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  void _submitAnswer() {
    if (_controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingrese una respuesta'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    widget.onAnswerSubmitted(_controller.text.trim());
  }

  @override
  void dispose() {
    _controller.dispose();
    _speech.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Row(
          children: [
            const Icon(Icons.mic, color: Colors.blue),
            const SizedBox(width: 8),
            const Text(
              'Tu respuesta:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const Spacer(),
            if (_speechAvailable)
              Text(
                _isListening ? 'Escuchando...' : 'Toca el micrófono',
                style: TextStyle(
                  fontSize: 12,
                  color: _isListening ? Colors.red : Colors.grey,
                ),
              ),
          ],
        ),

        const SizedBox(height: 12),

        // Input field
        TextField(
          controller: _controller,
          enabled: !widget.isAnswered,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Escribe o usa el micrófono para hablar...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: widget.isAnswered
                ? Colors.grey.shade100
                : Colors.white,
            suffixIcon: _speechAvailable && !widget.isAnswered
                ? IconButton(
                    icon: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: _isListening ? Colors.red : Colors.blue,
                    ),
                    onPressed: _isListening ? _stopListening : _startListening,
                  )
                : null,
          ),
        ),

        const SizedBox(height: 16),

        // Submit button
        ElevatedButton.icon(
          onPressed: widget.isAnswered ? null : _submitAnswer,
          icon: const Icon(Icons.send),
          label: const Text('Enviar Respuesta'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),

        // Listening indicator
        if (_isListening)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Text(
                  'Escuchando...',
                  style: TextStyle(
                    color: Colors.red[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

        // Ayuda
        if (!widget.isAnswered)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Responde en inglés. Intenta acercarte a la respuesta ideal.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
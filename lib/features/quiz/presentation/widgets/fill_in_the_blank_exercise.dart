// lib/features/quiz/presentation/widgets/fill_in_the_blank_exercise.dart
import 'package:flutter/material.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'dart:math';

class FillInTheBlankExercise extends StatefulWidget {
  final QuestionEntity question;
  // Callback para notificar al padre (el QuizCubit) si la respuesta fue correcta.
  final Function(bool isCorrect) onAnswered;

  const FillInTheBlankExercise({
    super.key,
    required this.question,
    required this.onAnswered,
  });

  @override
  State<FillInTheBlankExercise> createState() => _FillInTheBlankExerciseState();
}

class _FillInTheBlankExerciseState extends State<FillInTheBlankExercise> {
  late String _correctAnswerString;
  late List<String> _sentenceWords;
  late List<int> _blankIndices;
  late List<String> _wordBank;
  
  final List<String> _userAnswerWords = [];
  bool _isAnswered = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _setupExercise();
  }

  void _setupExercise() {
    // 1. Tomamos la primera respuesta correcta y la dividimos en palabras.
    _correctAnswerString = widget.question.correctAcceptableAnswersEn.first;
    _sentenceWords = _correctAnswerString.split(' ');

    // 2. Elegimos 2 índices al azar para convertirlos en espacios en blanco.
    _blankIndices = [];
    final random = Random();
    while (_blankIndices.length < 2 && _blankIndices.length < _sentenceWords.length) {
      final index = random.nextInt(_sentenceWords.length);
      if (!_blankIndices.contains(index)) {
        _blankIndices.add(index);
      }
    }
    _blankIndices.sort(); // Los ordenamos para llenarlos en orden.

    // 3. Creamos el banco de palabras.
    final correctWords = _blankIndices.map((i) => _sentenceWords[i]).toList();
    final allDistractors = widget.question.distractorsEn.join(' ').split(' ')..shuffle();
    
    _wordBank = [...correctWords, ...allDistractors.take(3)]..shuffle();
  }

  void _onWordSelected(String word) {
    setState(() {
      _userAnswerWords.add(word);
      _wordBank.remove(word);
    });
  }

  void _reset() {
    setState(() {
      _userAnswerWords.clear();
      _setupExercise(); // Esto barajará el banco de palabras de nuevo
    });
  }
  
  void _checkAnswer() {
    final correctWords = _blankIndices.map((i) => _sentenceWords[i]).toList();
    bool isCorrect = true;
    if (_userAnswerWords.length != correctWords.length) {
      isCorrect = false;
    } else {
      for (int i = 0; i < correctWords.length; i++) {
        if (_userAnswerWords[i] != correctWords[i]) {
          isCorrect = false;
          break;
        }
      }
    }
    
    setState(() {
      _isAnswered = true;
      _isCorrect = isCorrect;
    });
    
    // Notificamos al Cubit del resultado.
    widget.onAnswered(isCorrect);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // La pregunta
        Text(widget.question.questionTextEn, style: Theme.of(context).textTheme.headlineSmall),
        Text(widget.question.questionTextEs, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 32),
        
        // La frase con los espacios en blanco
        _buildSentenceView(),
        const SizedBox(height: 32),

        // El banco de palabras
        Text('Select the missing words:', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          alignment: WrapAlignment.center,
          children: _wordBank.map((word) => ActionChip(
            label: Text(word),
            onPressed: _userAnswerWords.length >= _blankIndices.length ? null : () => _onWordSelected(word),
          )).toList(),
        ),
        const Spacer(),
        
        // Botón de Reset y Check
        if (!_isAnswered)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              TextButton.icon(icon: const Icon(Icons.refresh), label: const Text('Reset'), onPressed: _reset),
              ElevatedButton(
                onPressed: _userAnswerWords.length == _blankIndices.length ? _checkAnswer : null,
                child: const Text('Check Answer'),
              ),
            ],
          )
      ],
    );
  }

  Widget _buildSentenceView() {
    int blankCounter = 0;
    final List<Widget> sentenceWidgets = [];
    
    for (int i = 0; i < _sentenceWords.length; i++) {
      if (_blankIndices.contains(i)) {
        final answerIndex = blankCounter;
        String textToShow = '__________';
        Color? color;

        if (answerIndex < _userAnswerWords.length) {
          textToShow = _userAnswerWords[answerIndex];
        }
        
        if (_isAnswered) {
          color = _isCorrect ? Colors.green : Colors.red;
        }
        
        sentenceWidgets.add(
          Text(
            '$textToShow ',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: color),
          ),
        );
        blankCounter++;
      } else {
        sentenceWidgets.add(Text('${_sentenceWords[i]} ', style: Theme.of(context).textTheme.bodyLarge));
      }
    }
    
    return Wrap(
      children: sentenceWidgets,
    );
  }
}
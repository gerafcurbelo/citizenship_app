// lib/features/quiz/presentation/widgets/written_answer_exercise.dart
import 'package:flutter/material.dart';
import 'package:citizenship_app/features/quiz/domain/entities/evaluation.dart';

// 1. Convertir la declaración de la clase a StatefulWidget
class WrittenAnswerExercise extends StatefulWidget {
  final String questionTextEn;
  final String questionTextEs;
  final Function(String answer) onAnswered;
  final bool isAnswered;
  final Evaluation evaluation;
  final String? feedback;

  const WrittenAnswerExercise({
    super.key,
    required this.questionTextEn,
    required this.questionTextEs,
    required this.onAnswered,
    required this.isAnswered,
    this.evaluation = Evaluation.none,
    this.feedback,
  });

  @override
  State<WrittenAnswerExercise> createState() => _WrittenAnswerExerciseState();
}

// 2. Crear la clase State que manejará el ciclo de vida
class _WrittenAnswerExerciseState extends State<WrittenAnswerExercise> {
  // 3. Declarar el controlador aquí
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    // 4. Inicializar el controlador cuando el widget se crea
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    // 5. Desechar el controlador cuando el widget se destruye para liberar memoria
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // La lógica de colores se queda igual
    Color borderColor;
    Color? cardColor;
    Color? textColor;
    
    // Para acceder a las propiedades (ej. evaluation), ahora usamos `widget.`
    switch (widget.evaluation) {
      case Evaluation.correct:
        borderColor = Colors.green;
        cardColor = Colors.green.shade50;
        textColor = Colors.green.shade800;
        break;
      case Evaluation.partiallyCorrect:
        borderColor = Colors.amber.shade700;
        cardColor = Colors.amber.shade50;
        textColor = Colors.amber.shade900;
        break;
      case Evaluation.incorrect:
        borderColor = Colors.red;
        cardColor = Colors.red.shade50;
        textColor = Colors.red.shade800;
        break;
      case Evaluation.none:
        borderColor = Colors.grey;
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
          const Spacer(),
          TextField(
            controller: _textController, // Usamos el controlador del state
            readOnly: widget.isAnswered,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: borderColor, width: 2.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: widget.isAnswered ? borderColor : Theme.of(context).primaryColor, width: 2.0),
              ),
              labelText: 'Type your answer here',
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 24),

          if (widget.isAnswered && widget.feedback != null)
            Card(
              color: cardColor,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(
                  widget.feedback!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            
          const Spacer(),
          
          if (!widget.isAnswered)
            ElevatedButton(
              child: const Text('Submit Answer'),
              onPressed: () {
                if (_textController.text.trim().isNotEmpty) {
                  widget.onAnswered(_textController.text.trim());
                }
              },
            ),
        ],
      ),
    );
  }
}
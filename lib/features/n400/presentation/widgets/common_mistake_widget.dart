// lib/features/n400/presentation/widgets/common_mistake_widget.dart

import 'package:flutter/material.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';

class CommonMistakeWidget extends StatelessWidget {
  final List<CommonMistake> mistakes;

  const CommonMistakeWidget({
    super.key,
    required this.mistakes,
  });

  @override
  Widget build(BuildContext context) {
    if (mistakes.isEmpty) return const SizedBox.shrink();

    return Card(
      color: Colors.orange.shade50,
      child: ExpansionTile(
        leading: const Icon(Icons.warning, color: Colors.orange),
        title: const Text(
          'Errores Comunes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${mistakes.length} errores a evitar'),
        children: mistakes.map((mistake) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Error
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.close,
                      color: Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        mistake.mistake,
                        style: TextStyle(
                          color: Colors.red[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Corrección
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check,
                      color: Colors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        mistake.correction,
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                if (mistake != mistakes.last) const Divider(height: 24),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
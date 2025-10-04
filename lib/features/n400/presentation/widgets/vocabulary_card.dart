// lib/features/n400/presentation/widgets/vocabulary_card.dart

import 'package:flutter/material.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';

class VocabularyCard extends StatelessWidget {
  final KeyVocabulary vocabulary;

  const VocabularyCard({
    super.key,
    required this.vocabulary,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.purple.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icono
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.school,
                color: Colors.purple,
                size: 20,
              ),
            ),

            const SizedBox(width: 12),

            // Contenido
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Término en inglés
                  Text(
                    vocabulary.term,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.purple,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Traducción
                  Text(
                    vocabulary.translation,
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.purple[700],
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Definición
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      vocabulary.definition,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
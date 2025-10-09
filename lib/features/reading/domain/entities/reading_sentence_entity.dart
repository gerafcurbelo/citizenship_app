// lib/features/reading/domain/entities/reading_sentence_entity.dart
import 'package:equatable/equatable.dart';

class ReadingSentenceEntity extends Equatable {
  final int id;
  final String text;
  final String category;
  final String audioUrl; // 🆕 AÑADE ESTA LÍNEA

  const ReadingSentenceEntity({
    required this.id,
    required this.text,
    required this.category,
    required this.audioUrl, // 🆕 AÑADE ESTA LÍNEA
  });

  @override
  List<Object?> get props => [id, text, category, audioUrl]; // 🆕 AÑADE ESTA LÍNEA
}
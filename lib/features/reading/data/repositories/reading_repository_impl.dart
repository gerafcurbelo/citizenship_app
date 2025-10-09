// lib/features/reading/data/repositories/reading_repository_impl.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:citizenship_app/features/reading/domain/entities/reading_sentence_entity.dart';

class ReadingRepository {
  // Caché en memoria para no leer el archivo cada vez
  List<ReadingSentenceEntity>? _cachedSentences;

  Future<List<ReadingSentenceEntity>> getReadingSentences() async {
    if (_cachedSentences != null) {
      return _cachedSentences!;
    }

    try {
      // 1. Cargar el contenido del archivo JSON
      final String jsonString = await rootBundle.loadString('assets/reading_sentences.json');
      
      // 2. Decodificar el JSON a una lista de mapas
      final List<dynamic> jsonList = json.decode(jsonString);

      // 3. Convertir cada mapa a un objeto ReadingSentenceEntity
      final sentences = jsonList.map((json) {
        return ReadingSentenceEntity(
          id: json['id'],
          text: json['text'],
          category: json['category'],
          audioUrl: json['audioUrl'],
        );
      }).toList();

      _cachedSentences = sentences;
      return sentences;
    } catch (e) {
      // Si algo falla, retorna una lista vacía y muestra el error
      print('Error loading reading sentences: $e');
      return [];
    }
  }
}
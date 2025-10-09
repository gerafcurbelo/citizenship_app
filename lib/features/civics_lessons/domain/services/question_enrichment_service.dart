// lib/features/civics_lessons/domain/services/question_enrichment_service.dart

import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/enriched_question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/domain/usecases/get_dynamic_question_data.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

/// ✅ MEJORADO: Servicio de enriquecimiento con procesamiento paralelo
class QuestionEnrichmentService {
  final GetDynamicQuestionData _getDynamicData;
  final LoggerService _logger;
  
  // ✅ NUEVO: Caché de datos dinámicos ya obtenidos
  final Map<String, DynamicQuestionData> _dynamicDataCache = {};

  QuestionEnrichmentService({
    required GetDynamicQuestionData getDynamicData,
    required LoggerService logger,
  })  : _getDynamicData = getDynamicData,
        _logger = logger;

  /// ✅ MEJORADO: Enriquece preguntas en PARALELO con límite de concurrencia
  /// 
  /// [questions] - Lista de preguntas a enriquecer
  /// [stateCode] - Código del estado del usuario (para preguntas estatales)
  /// [language] - 'en' o 'es'
  /// [maxConcurrent] - Máximo de peticiones simultáneas (default: 10)
  Future<List<QuestionEntity>> enrichQuestions({
    required List<QuestionEntity> questions,
    String? stateCode,
    String language = 'en',
    int maxConcurrent = 10,
  }) async {
    final startTime = DateTime.now();
    
    _logger.logInfo('🔄 Starting question enrichment', data: {
      'totalQuestions': questions.length,
      'stateCode': stateCode,
      'language': language,
    });

    // Separar preguntas dinámicas de estáticas
    final dynamicQuestions = <int, QuestionEntity>{};
    final staticQuestions = <int, QuestionEntity>{};

    for (int i = 0; i < questions.length; i++) {
      final question = questions[i];
      if (question.isLocalApiQuestion && question.localAnswerKey.isNotEmpty) {
        dynamicQuestions[i] = question;
      } else {
        staticQuestions[i] = question;
      }
    }

    _logger.logInfo('📊 Question analysis', data: {
      'dynamicCount': dynamicQuestions.length,
      'staticCount': staticQuestions.length,
    });

    // Si no hay preguntas dinámicas, retornar original
    if (dynamicQuestions.isEmpty) {
      _logger.logInfo('✅ No dynamic questions, returning original list');
      return questions;
    }

    // ✅ NUEVO: Procesar dinámicas en PARALELO con límite de concurrencia
    final enrichedDynamic = await _enrichQuestionsInParallel(
      dynamicQuestions,
      stateCode: stateCode,
      language: language,
      maxConcurrent: maxConcurrent,
    );

    // Reconstruir lista en orden original
    final enrichedQuestions = List<QuestionEntity>.filled(questions.length, questions[0]);
    
    staticQuestions.forEach((index, question) {
      enrichedQuestions[index] = question;
    });
    
    enrichedDynamic.forEach((index, question) {
      enrichedQuestions[index] = question;
    });

    final duration = DateTime.now().difference(startTime);
    _logger.logInfo('✅ Question enrichment completed', data: {
      'totalQuestions': questions.length,
      'dynamicEnriched': enrichedDynamic.length,
      'durationMs': duration.inMilliseconds,
    });

    _logger.logEvent('questions_enriched', parameters: {
      'count': questions.length,
      'dynamic_count': dynamicQuestions.length,
      'duration_ms': duration.inMilliseconds,
    });

    return enrichedQuestions;
  }

  /// ✅ NUEVO: Enriquece preguntas dinámicas en paralelo con límite
  Future<Map<int, QuestionEntity>> _enrichQuestionsInParallel(
    Map<int, QuestionEntity> questions, {
    String? stateCode,
    String language = 'en',
    int maxConcurrent = 10,
  }) async {
    final enriched = <int, QuestionEntity>{};
    final entries = questions.entries.toList();
    
    // Procesar en lotes para controlar concurrencia
    for (int i = 0; i < entries.length; i += maxConcurrent) {
      final batch = entries.skip(i).take(maxConcurrent).toList();
      
      _logger.logInfo('🔄 Processing batch', data: {
        'batchStart': i,
        'batchSize': batch.length,
      });
      
      // Procesar lote en paralelo
      final futures = batch.map((entry) {
        return _enrichSingleQuestion(
          entry.value,
          stateCode: stateCode,
          language: language,
        ).then((enrichedQuestion) => MapEntry(entry.key, enrichedQuestion));
      }).toList();
      
      final results = await Future.wait(futures);
      
      // Agregar resultados al mapa
      for (final result in results) {
        enriched[result.key] = result.value;
      }
    }
    
    return enriched;
  }

  /// Enriquece una pregunta individual (con caché)
  Future<QuestionEntity> _enrichSingleQuestion(
    QuestionEntity question, {
    String? stateCode,
    String language = 'en',
  }) async {
    try {
      // ✅ NUEVO: Verificar caché primero
      final cacheKey = _buildCacheKey(question.localAnswerKey, stateCode, language);
      
      if (_dynamicDataCache.containsKey(cacheKey)) {
        _logger.logInfo('✅ Using cached dynamic data', data: {
          'questionId': question.id,
          'key': question.localAnswerKey,
        });
        
        return _createEnrichedQuestion(
          question,
          _dynamicDataCache[cacheKey]!,
          language,
        );
      }

      // Obtener datos dinámicos
      _logger.logInfo('🔄 Fetching dynamic data', data: {
        'questionId': question.id,
        'key': question.localAnswerKey,
      });

      final result = await _getDynamicData(
        localAnswerKey: question.localAnswerKey,
        stateCode: stateCode,
        language: language,
      );

      return result.fold(
        (failure) {
          _logger.logWarning('Failed to enrich question', data: {
            'questionId': question.id,
            'error': failure.message,
          });
          // Si falla, devolver la pregunta original
          return question;
        },
        (dynamicData) {
          // ✅ NUEVO: Guardar en caché
          _dynamicDataCache[cacheKey] = dynamicData;
          
          _logger.logInfo('✅ Question enriched successfully', data: {
            'questionId': question.id,
            'answersCount': dynamicData.answers.length,
          });

          return _createEnrichedQuestion(
            question,
            dynamicData,
            language,
          );
        },
      );
    } catch (e, stackTrace) {
      _logger.logError('Error enriching question',
        error: e,
        stackTrace: stackTrace,
        data: {'questionId': question.id},
      );
      return question;
    }
  }

  /// Crea una pregunta enriquecida con los datos dinámicos
  QuestionEntity _createEnrichedQuestion(
    QuestionEntity original,
    DynamicQuestionData dynamicData,
    String language,
  ) {
    // Reemplazar las respuestas vacías con las dinámicas
    final answersEn = language == 'en' 
        ? dynamicData.answers 
        : original.correctAcceptableAnswersEn;
    final answersEs = language == 'es' 
        ? dynamicData.answers 
        : original.correctAcceptableAnswersEs;

    // Crear explicación dinámica si tiene template
    String explanationEn = original.explanationEn;
    String explanationEs = original.explanationEs;

    if (dynamicData.answers.isNotEmpty) {
      final name = dynamicData.answers.first;
      
      // Reemplazar {name} en las explicaciones si existen templates
      if (original.explanationEn.contains('{name}')) {
        explanationEn = original.explanationEn.replaceAll('{name}', name);
      }
      if (original.explanationEs.contains('{name}')) {
        explanationEs = original.explanationEs.replaceAll('{name}', name);
      }

      // Si hay información adicional (como partido político)
      if (dynamicData.additionalInfo != null) {
        final party = dynamicData.additionalInfo!['party'] as String?;
        if (party != null) {
          if (explanationEn.contains('{party}')) {
            explanationEn = explanationEn.replaceAll('{party}', party);
          }
          if (explanationEs.contains('{party}')) {
            explanationEs = explanationEs.replaceAll('{party}', party);
          }
        }
      }
    }

    return EnrichedQuestionEntity(
      id: original.id,
      sectionEn: original.sectionEn,
      sectionEs: original.sectionEs,
      topicEn: original.topicEn,
      topicEs: original.topicEs,
      questionTextEn: original.questionTextEn,
      questionTextEs: original.questionTextEs,
      isLocalApiQuestion: original.isLocalApiQuestion,
      localAnswerKey: original.localAnswerKey,
      correctAcceptableAnswersEn: answersEn,
      correctAcceptableAnswersEs: answersEs,
      distractorsEn: original.distractorsEn,
      distractorsEs: original.distractorsEs,
      is6520Question: original.is6520Question,
      imageUrl: original.imageUrl,
      sourceUrl: original.sourceUrl,
      multiSelectRecommended: original.multiSelectRecommended,
      recommendedSelections: original.recommendedSelections,
      explanationEn: explanationEn,
      explanationEs: explanationEs,
      audioUrlEn: original.audioUrlEn,
      tagsEn: original.tagsEn,
      tagsEs: original.tagsEs,
      dynamicImageUrl: dynamicData.imageUrl,
      additionalInfo: dynamicData.additionalInfo,
    );
  }

  /// ✅ NUEVO: Construye clave de caché única
  String _buildCacheKey(String answerKey, String? stateCode, String language) {
    return '${answerKey}_${stateCode ?? 'federal'}_$language';
  }

  /// ✅ NUEVO: Limpia el caché (útil para testing)
  void clearCache() {
    _dynamicDataCache.clear();
    _logger.logInfo('🧹 Dynamic data cache cleared');
  }

  /// ✅ NUEVO: Pre-carga datos dinámicos para un estado
  Future<void> precacheDynamicData({
    required String? stateCode,
    String language = 'en',
  }) async {
    _logger.logInfo('🔄 Pre-caching dynamic data', data: {
      'stateCode': stateCode,
      'language': language,
    });

    // Pre-cargar claves comunes
    final commonKeys = [
      'us_president',
      'us_vice_president',
      'us_speaker_house',
      'us_chief_justice',
      if (stateCode != null) ...[
        'us_state_governor',
        'us_state_senators',
        'us_state_capital',
      ],
    ];

    final futures = commonKeys.map((key) {
      return _getDynamicData(
        localAnswerKey: key,
        stateCode: stateCode,
        language: language,
      ).then((result) {
        result.fold(
          (failure) {
            _logger.logWarning('Failed to precache', data: {'key': key});
          },
          (data) {
            final cacheKey = _buildCacheKey(key, stateCode, language);
            _dynamicDataCache[cacheKey] = data;
          },
        );
      });
    }).toList();

    await Future.wait(futures);

    _logger.logInfo('✅ Pre-caching completed', data: {
      'cachedKeys': _dynamicDataCache.length,
    });
  }
}
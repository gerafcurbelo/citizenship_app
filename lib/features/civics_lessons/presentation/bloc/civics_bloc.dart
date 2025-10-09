// lib/features/civics_lessons/presentation/bloc/civics_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:citizenship_app/features/civics_lessons/domain/services/question_enrichment_service.dart';
import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/civics_lessons/domain/entities/question_entity.dart';
import 'package:citizenship_app/features/civics_lessons/domain/usecases/get_civics_questions.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

part 'civics_event.dart';
part 'civics_state.dart';

/// ✅ MEJORADO: CivicsBloc con caché y manejo de estado robusto
class CivicsBloc extends Bloc<CivicsEvent, CivicsState> {
  final GetCivicsQuestions _getCivicsQuestions;
  final QuestionEnrichmentService _enrichmentService;
  final LoggerService _logger;

  // ✅ NUEVO: Caché de preguntas ya enriquecidas por estado
  final Map<String, List<QuestionEntity>> _enrichedQuestionsCache = {};

  CivicsBloc({
    required GetCivicsQuestions getCivicsQuestions,
    required QuestionEnrichmentService enrichmentService,
    required LoggerService logger,
  })  : _getCivicsQuestions = getCivicsQuestions,
        _enrichmentService = enrichmentService,
        _logger = logger,
        super(CivicsInitial()) {
    on<LoadCivicsQuestions>(_onLoadCivicsQuestions);
    on<RefreshCivicsQuestions>(_onRefreshCivicsQuestions);
  }

  /// ✅ MEJORADO: Carga con caché inteligente
  Future<void> _onLoadCivicsQuestions(
    LoadCivicsQuestions event,
    Emitter<CivicsState> emit,
  ) async {
    // Verificar si ya tenemos datos en caché para este estado/idioma
    final cacheKey = _buildCacheKey(event.userStateCode, event.language);
    
    if (_enrichedQuestionsCache.containsKey(cacheKey)) {
      _logger.logInfo('✅ Using cached enriched questions', data: {
        'stateCode': event.userStateCode,
        'language': event.language,
        'cacheKey': cacheKey,
      });
      
      emit(CivicsLoaded(_enrichedQuestionsCache[cacheKey]!));
      return;
    }

    // Si no hay caché, cargar y enriquecer
    emit(CivicsLoading());
    _logger.logInfo('🔄 Loading civics questions', data: {
      'stateCode': event.userStateCode,
      'language': event.language,
    });

    final result = await _getCivicsQuestions();

    await result.fold(
      (failure) async {
        _logger.logError('Failed to load civics questions', 
          data: {'error': failure.message}
        );
        emit(CivicsError(failure.message));
      },
      (questions) async {
        _logger.logInfo('✅ Civics questions loaded from repository', 
          data: {'count': questions.length}
        );

        // Enriquecer preguntas
        try {
          final enrichedQuestions = await _enrichmentService.enrichQuestions(
            questions: questions,
            stateCode: event.userStateCode,
            language: event.language ?? 'en',
          );

          _logger.logInfo('✅ Questions enriched successfully', 
            data: {'count': enrichedQuestions.length}
          );

          // Guardar en caché
          _enrichedQuestionsCache[cacheKey] = enrichedQuestions;

          emit(CivicsLoaded(enrichedQuestions));
        } catch (e, stackTrace) {
          _logger.logError(
            'Error during question enrichment',
            error: e,
            stackTrace: stackTrace,
          );
          
          // Si falla el enriquecimiento, al menos mostrar las preguntas básicas
          _logger.logInfo('⚠️ Falling back to non-enriched questions');
          emit(CivicsLoaded(questions));
        }
      },
    );
  }

  /// ✅ NUEVO: Forzar recarga (limpia caché)
  Future<void> _onRefreshCivicsQuestions(
    RefreshCivicsQuestions event,
    Emitter<CivicsState> emit,
  ) async {
    _logger.logInfo('🔄 Forcing refresh of civics questions');
    
    // Limpiar cachés
    _enrichedQuestionsCache.clear();
    _enrichmentService.clearCache();
    
    // Recargar
    add(LoadCivicsQuestions(
      userStateCode: event.userStateCode,
      language: event.language,
    ));
  }

  /// Construye clave de caché única por estado/idioma
  String _buildCacheKey(String? stateCode, String? language) {
    return '${stateCode ?? 'none'}_${language ?? 'en'}';
  }

  @override
  Future<void> close() {
    // Limpiar caché al cerrar
    _enrichedQuestionsCache.clear();
    return super.close();
  }
}
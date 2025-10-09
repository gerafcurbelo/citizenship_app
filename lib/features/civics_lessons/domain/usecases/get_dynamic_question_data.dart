// lib/features/civics_lessons/domain/usecases/get_dynamic_question_data.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/civics_lessons/data/repositories/political_officials_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

class GetDynamicQuestionData {
  final PoliticalOfficialsRepository _repository;
  final LoggerService _logger;

  GetDynamicQuestionData({
    required PoliticalOfficialsRepository repository,
    required LoggerService logger,
  })  : _repository = repository,
        _logger = logger;

  /// Obtiene los datos dinámicos para una pregunta específica
  /// 
  /// [localAnswerKey] - Clave que identifica qué información buscar
  /// [stateCode] - Código del estado del usuario (opcional, para preguntas estatales)
  /// [language] - 'en' o 'es'
  /// 
  /// Returns una lista de respuestas aceptables y la URL de la imagen
  Future<Either<Failure, DynamicQuestionData>> call({
    required String localAnswerKey,
    String? stateCode,
    String language = 'en',
  }) async {
    try {
      _logger.logInfo('Getting dynamic question data', data: {
        'key': localAnswerKey,
        'state': stateCode,
        'language': language,
      });

      // Determinar si es pregunta federal o estatal
      if (_isFederalQuestion(localAnswerKey)) {
        return await _getFederalQuestionData(localAnswerKey, language);
      } else if (_isStateQuestion(localAnswerKey)) {
        if (stateCode == null) {
          _logger.logWarning('State code is null for state question', 
            data: {'key': localAnswerKey}
          );
          return Left(DataFailure(
            message: 'State code required for state-level questions',
          ));
        }
        return await _getStateQuestionData(localAnswerKey, stateCode, language);
      } else {
        _logger.logWarning('Unknown question type', data: {'key': localAnswerKey});
        return Left(DataFailure(
          message: 'Unknown question type: $localAnswerKey',
        ));
      }
    } catch (e, stackTrace) {
      _logger.logError('Error getting dynamic question data',
        error: e,
        stackTrace: stackTrace,
      );
      return Left(DataFailure(
        message: 'Error al obtener datos de la pregunta',
      ));
    }
  }

  Future<Either<Failure, DynamicQuestionData>> _getFederalQuestionData(
    String key,
    String language,
  ) async {
    final result = await _repository.getFederalOfficials();

    return result.fold(
      (failure) => Left(failure),
      (officials) {
        final data = _extractDataFromKey(key, officials, language);
        return Right(data);
      },
    );
  }

  Future<Either<Failure, DynamicQuestionData>> _getStateQuestionData(
    String key,
    String stateCode,
    String language,
  ) async {
    final result = await _repository.getStateOfficials(stateCode);

    return result.fold(
      (failure) => Left(failure),
      (officials) {
        final data = _extractDataFromKey(key, officials, language);
        return Right(data);
      },
    );
  }

  DynamicQuestionData _extractDataFromKey(
    String key,
    Map<String, dynamic> officials,
    String language,
  ) {
    final nameKey = language == 'en' ? 'nameEn' : 'nameEs';
    
    switch (key) {
      // ==================== PREGUNTAS FEDERALES ====================
      case 'us_president':
        final president = officials['president'] as Map<String, dynamic>?;
        return DynamicQuestionData(
          answers: [president?[nameKey] ?? 'Unknown'],
          imageUrl: president?['imageUrl'],
          additionalInfo: {
            'party': president?['party'],
          },
        );

      case 'us_vice_president':
        final vp = officials['vicePresident'] as Map<String, dynamic>?;
        return DynamicQuestionData(
          answers: [vp?[nameKey] ?? 'Unknown'],
          imageUrl: vp?['imageUrl'],
        );

      case 'us_speaker_house':
        final speaker = officials['speakerHouse'] as Map<String, dynamic>?;
        return DynamicQuestionData(
          answers: [speaker?[nameKey] ?? 'Unknown'],
          imageUrl: speaker?['imageUrl'],
        );

      case 'us_chief_justice':
        final chief = officials['chiefJustice'] as Map<String, dynamic>?;
        return DynamicQuestionData(
          answers: [chief?[nameKey] ?? 'Unknown'],
          imageUrl: chief?['imageUrl'],
        );

      case 'us_president_party':
        final president = officials['president'] as Map<String, dynamic>?;
        final party = president?['party'] as String?;
        return DynamicQuestionData(
          answers: party != null ? [party] : ['Unknown'],
          imageUrl: president?['imageUrl'],
        );

      case 'us_house_representative':
        // Esta necesita datos del usuario específico, no federales
        // Por ahora retornamos Unknown, pero idealmente debería venir de Google Civic API
        return DynamicQuestionData(
          answers: ['Check your representative'],
          imageUrl: null,
        );

      // ==================== PREGUNTAS ESTATALES ====================
      // ⚠️ IMPORTANTE: Estas keys deben empezar con 'us_state_' o 'state_'
      
      case 'us_state_governor':
      case 'state_governor':
        final governor = officials['governor'] as Map<String, dynamic>?;
        return DynamicQuestionData(
          answers: [governor?[nameKey] ?? 'Unknown'],
          imageUrl: governor?['imageUrl'],
        );

      case 'us_state_senator':
      case 'us_state_senators':
      case 'state_senators':
        final senators = officials['senators'] as List?;
        final senatorNames = senators
            ?.map((s) => s[nameKey] as String? ?? 'Unknown')
            .toList() ?? ['Unknown', 'Unknown'];
        return DynamicQuestionData(
          answers: senatorNames,
          imageUrl: senators?.isNotEmpty == true 
              ? senators![0]['imageUrl'] 
              : null,
        );

      case 'us_state_capital':
      case 'state_capital':
        final capital = officials['capital'] as Map<String, dynamic>?;
        final capitalName = capital?[language] as String?;
        return DynamicQuestionData(
          answers: [capitalName ?? 'Unknown'],
          imageUrl: null,
        );

      default:
        _logger.logWarning('Unhandled question key in extract', data: {'key': key});
        return DynamicQuestionData(
          answers: ['Unknown'],
          imageUrl: null,
        );
    }
  }

  /// Determina si una pregunta es de nivel federal
  bool _isFederalQuestion(String key) {
    // Lista explícita de preguntas federales
    const federalKeys = {
      'us_president',
      'us_vice_president',
      'us_speaker_house',
      'us_chief_justice',
      'us_president_party',
      'us_house_representative',
    };
    
    return federalKeys.contains(key);
  }

  /// Determina si una pregunta es de nivel estatal
  bool _isStateQuestion(String key) {
    // Lista explícita de preguntas estatales
    const stateKeys = {
      'us_state_governor',
      'state_governor',
      'us_state_senator',
      'us_state_senators',
      'state_senators',
      'us_state_capital',
      'state_capital',
    };
    
    return stateKeys.contains(key);
  }
}

/// Datos dinámicos para una pregunta
class DynamicQuestionData {
  final List<String> answers;
  final String? imageUrl;
  final Map<String, dynamic>? additionalInfo;

  DynamicQuestionData({
    required this.answers,
    this.imageUrl,
    this.additionalInfo,
  });
}
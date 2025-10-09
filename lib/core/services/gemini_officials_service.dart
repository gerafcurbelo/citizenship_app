// lib/core/services/gemini_officials_service.dart

import 'dart:convert';
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

class GeminiOfficialsService {
  final LoggerService _logger;
  final Gemini _gemini;

  static const Duration _timeout = Duration(seconds: 30);

  GeminiOfficialsService({
    required LoggerService logger,
    Gemini? gemini,
  })  : _logger = logger,
        _gemini = gemini ?? Gemini.instance;

  /// Obtiene funcionarios federales de EE.UU. usando Gemini
  Future<Map<String, dynamic>> getFederalOfficials() async {
    try {
      _logger.logInfo('Fetching federal officials from Gemini');

      final prompt = '''
As of today's date, please provide the current United States federal officials in JSON format.
Current date context: October 2025

Return ONLY a valid JSON object with this EXACT structure (no markdown, no explanation):
{
  "president": {
    "nameEn": "Full Name",
    "nameEs": "Full Name",
    "party": "Party Name",
    "imageUrl": null
  },
  "vicePresident": {
    "nameEn": "Full Name",
    "nameEs": "Full Name",
    "party": "Party Name",
    "imageUrl": null
  },
  "speakerHouse": {
    "nameEn": "Full Name",
    "nameEs": "Full Name",
    "party": "Party Name",
    "imageUrl": null
  },
  "chiefJustice": {
    "nameEn": "Full Name",
    "nameEs": "Full Name",
    "party": null,
    "imageUrl": null
  }
}

CRITICAL: Return ONLY the JSON object, nothing else. No markdown code blocks, no explanations.
''';

      final response = await _gemini.text(prompt).timeout(
        _timeout,
        onTimeout: () {
          throw Exception('Gemini request timed out');
        },
      );

      final text = response?.output?.trim();

      if (text == null || text.isEmpty) {
        _logger.logError('Empty response from Gemini');
        throw Exception('Empty response from Gemini');
      }

      // Limpiar markdown si existe
      String cleanText = _cleanJsonResponse(text);

      // Parsear JSON
      final jsonData = jsonDecode(cleanText) as Map<String, dynamic>;

      _logger.logInfo('Federal officials fetched from Gemini', data: {
        'president': jsonData['president']?['nameEn'],
        'vicePresident': jsonData['vicePresident']?['nameEn'],
        'speaker': jsonData['speakerHouse']?['nameEn'],
        'chiefJustice': jsonData['chiefJustice']?['nameEn'],
      });

      return jsonData;
    } catch (e, stackTrace) {
      _logger.logError('Error fetching federal officials from Gemini',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Obtiene funcionarios estatales usando Gemini
  Future<Map<String, dynamic>> getStateOfficials(String stateCode) async {
    try {
      _logger.logInfo('Fetching state officials from Gemini',
        data: {'stateCode': stateCode}
      );

      final stateName = _getStateName(stateCode);
      
      final prompt = '''
As of today's date, please provide the current $stateName state officials in JSON format.
Current date context: October 2025

Return ONLY a valid JSON object with this EXACT structure (no markdown, no explanation):
{
  "governor": {
    "nameEn": "Full Name",
    "nameEs": "Full Name",
    "party": "Party Name",
    "imageUrl": null
  },
  "senators": [
    {
      "nameEn": "Full Name of Senator 1",
      "nameEs": "Full Name of Senator 1",
      "party": "Party Name",
      "imageUrl": null
    },
    {
      "nameEn": "Full Name of Senator 2",
      "nameEs": "Full Name of Senator 2",
      "party": "Party Name",
      "imageUrl": null
    }
  ],
  "capital": {
    "en": "Capital City Name",
    "es": "Capital City Name"
  }
}

CRITICAL: Return ONLY the JSON object, nothing else. No markdown code blocks, no explanations.
''';

      final response = await _gemini.text(prompt).timeout(
        _timeout,
        onTimeout: () {
          throw Exception('Gemini request timed out');
        },
      );

      final text = response?.output?.trim();

      if (text == null || text.isEmpty) {
        _logger.logError('Empty response from Gemini', data: {
          'stateCode': stateCode
        });
        throw Exception('Empty response from Gemini');
      }

      // Limpiar markdown si existe
      String cleanText = _cleanJsonResponse(text);

      // Parsear JSON
      final jsonData = jsonDecode(cleanText) as Map<String, dynamic>;

      _logger.logInfo('State officials fetched from Gemini', data: {
        'stateCode': stateCode,
        'governor': jsonData['governor']?['nameEn'],
        'capital': jsonData['capital']?['en'],
      });

      return jsonData;
    } catch (e, stackTrace) {
      _logger.logError('Error fetching state officials from Gemini',
        error: e,
        stackTrace: stackTrace,
        data: {'stateCode': stateCode},
      );
      rethrow;
    }
  }

  /// Limpia la respuesta JSON de Gemini
  String _cleanJsonResponse(String text) {
    String cleanText = text.trim();
    
    // Remover bloques de código markdown
    if (cleanText.startsWith('```json')) {
      cleanText = cleanText.substring(7);
    } else if (cleanText.startsWith('```')) {
      cleanText = cleanText.substring(3);
    }
    
    if (cleanText.endsWith('```')) {
      cleanText = cleanText.substring(0, cleanText.length - 3);
    }
    
    return cleanText.trim();
  }

  /// Obtiene el nombre completo del estado
  String _getStateName(String stateCode) {
    const stateNames = {
      'AL': 'Alabama', 'AK': 'Alaska', 'AZ': 'Arizona', 'AR': 'Arkansas',
      'CA': 'California', 'CO': 'Colorado', 'CT': 'Connecticut', 'DE': 'Delaware',
      'FL': 'Florida', 'GA': 'Georgia', 'HI': 'Hawaii', 'ID': 'Idaho',
      'IL': 'Illinois', 'IN': 'Indiana', 'IA': 'Iowa', 'KS': 'Kansas',
      'KY': 'Kentucky', 'LA': 'Louisiana', 'ME': 'Maine', 'MD': 'Maryland',
      'MA': 'Massachusetts', 'MI': 'Michigan', 'MN': 'Minnesota', 'MS': 'Mississippi',
      'MO': 'Missouri', 'MT': 'Montana', 'NE': 'Nebraska', 'NV': 'Nevada',
      'NH': 'New Hampshire', 'NJ': 'New Jersey', 'NM': 'New Mexico', 'NY': 'New York',
      'NC': 'North Carolina', 'ND': 'North Dakota', 'OH': 'Ohio', 'OK': 'Oklahoma',
      'OR': 'Oregon', 'PA': 'Pennsylvania', 'RI': 'Rhode Island', 'SC': 'South Carolina',
      'SD': 'South Dakota', 'TN': 'Tennessee', 'TX': 'Texas', 'UT': 'Utah',
      'VT': 'Vermont', 'VA': 'Virginia', 'WA': 'Washington', 'WV': 'West Virginia',
      'WI': 'Wisconsin', 'WY': 'Wyoming',
    };
    
    return stateNames[stateCode] ?? stateCode;
  }

  void dispose() {
    // Gemini no necesita dispose
  }
}
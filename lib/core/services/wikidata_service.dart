// lib/core/services/wikidata_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:citizenship_app/core/services/logger_service.dart';

class WikidataService {
  final LoggerService _logger;
  final http.Client _client;
  
  static const String _sparqlEndpoint = 'https://query.wikidata.org/sparql';

  WikidataService({
    required LoggerService logger,
    http.Client? client,
  })  : _logger = logger,
        _client = client ?? http.Client();

  /// Obtiene funcionarios federales de EE.UU.
  Future<Map<String, dynamic>> getFederalOfficials() async {
    try {
      _logger.logInfo('Fetching federal officials from Wikidata');

      final president = await _getCurrentOfficial('Q11696'); // US President
      final vicePresident = await _getCurrentOfficial('Q11699'); // US VP
      final speakerHouse = await _getCurrentOfficial('Q912994'); // Speaker
      final chiefJustice = await _getCurrentOfficial('Q4416090'); // Chief Justice

      return {
        'president': president,
        'vicePresident': vicePresident,
        'speakerHouse': speakerHouse,
        'chiefJustice': chiefJustice,
      };
    } catch (e, stackTrace) {
      _logger.logError('Error fetching federal officials', 
        error: e, 
        stackTrace: stackTrace
      );
      rethrow;
    }
  }

  /// Obtiene funcionarios estatales por código de estado
  Future<Map<String, dynamic>> getStateOfficials(String stateCode) async {
    try {
      _logger.logInfo('Fetching state officials from Wikidata', 
        data: {'stateCode': stateCode}
      );

      // Mapeo de códigos de estado a IDs de Wikidata
      final stateWikidataId = _getStateWikidataId(stateCode);
      
      final governor = await _getStateGovernor(stateWikidataId);
      final senators = await _getStateSenators(stateCode);
      final capital = await _getStateCapital(stateWikidataId);

      return {
        'governor': governor,
        'senators': senators,
        'capital': capital,
      };
    } catch (e, stackTrace) {
      _logger.logError('Error fetching state officials', 
        error: e, 
        stackTrace: stackTrace,
        data: {'stateCode': stateCode}
      );
      rethrow;
    }
  }

  /// Obtiene el funcionario actual de un cargo específico
  Future<Map<String, dynamic>> _getCurrentOfficial(String positionId) async {
    final query = '''
      SELECT ?person ?personLabel ?image ?party ?partyLabel WHERE {
        ?person wdt:P39 wd:$positionId.
        ?person wdt:P580 ?startTime.
        FILTER NOT EXISTS { ?person wdt:P582 ?endTime }
        OPTIONAL { ?person wdt:P18 ?image }
        OPTIONAL { 
          ?person wdt:P102 ?party.
        }
        SERVICE wikibase:label { bd:serviceParam wikibase:language "en,es". }
      }
      LIMIT 1
    ''';

    final result = await _executeSparqlQuery(query);
    
    if (result.isEmpty) {
      return {
        'nameEn': 'Unknown',
        'nameEs': 'Desconocido',
        'imageUrl': null,
        'party': null,
      };
    }

    final binding = result.first;
    return {
      'nameEn': binding['personLabel']?['value'] ?? 'Unknown',
      'nameEs': binding['personLabel']?['value'] ?? 'Desconocido',
      'imageUrl': binding['image']?['value'],
      'party': binding['partyLabel']?['value'],
    };
  }

  /// Obtiene el gobernador actual de un estado
  Future<Map<String, dynamic>> _getStateGovernor(String stateId) async {
    final query = '''
      SELECT ?person ?personLabel ?image WHERE {
        ?person wdt:P39 ?position.
        ?position wdt:P279* wd:Q889821.
        ?position wdt:P1001 wd:$stateId.
        ?person wdt:P580 ?startTime.
        FILTER NOT EXISTS { ?person wdt:P582 ?endTime }
        OPTIONAL { ?person wdt:P18 ?image }
        SERVICE wikibase:label { bd:serviceParam wikibase:language "en,es". }
      }
      LIMIT 1
    ''';

    final result = await _executeSparqlQuery(query);
    
    if (result.isEmpty) {
      return {
        'nameEn': 'Unknown',
        'nameEs': 'Desconocido',
        'imageUrl': null,
      };
    }

    final binding = result.first;
    return {
      'nameEn': binding['personLabel']?['value'] ?? 'Unknown',
      'nameEs': binding['personLabel']?['value'] ?? 'Desconocido',
      'imageUrl': binding['image']?['value'],
    };
  }

  /// Obtiene los senadores actuales de un estado
  Future<List<Map<String, dynamic>>> _getStateSenators(String stateCode) async {
    // Para senadores usamos una lista predefinida actualizada manualmente
    // ya que Wikidata puede tener inconsistencias con senadores por estado
    final senators = _getSenatorsByState(stateCode);
    
    final results = <Map<String, dynamic>>[];
    for (final senatorName in senators) {
      final senator = await _getPersonByName(senatorName);
      results.add(senator);
    }
    
    return results;
  }

  /// Obtiene la capital de un estado
  Future<Map<String, String>> _getStateCapital(String stateId) async {
    final query = '''
      SELECT ?capital ?capitalLabel WHERE {
        wd:$stateId wdt:P36 ?capital.
        SERVICE wikibase:label { bd:serviceParam wikibase:language "en,es". }
      }
      LIMIT 1
    ''';

    final result = await _executeSparqlQuery(query);
    
    if (result.isEmpty) {
      return {'en': 'Unknown', 'es': 'Desconocida'};
    }

    final binding = result.first;
    return {
      'en': binding['capitalLabel']?['value'] ?? 'Unknown',
      'es': binding['capitalLabel']?['value'] ?? 'Desconocida',
    };
  }

  /// Obtiene información de una persona por nombre
  Future<Map<String, dynamic>> _getPersonByName(String name) async {
    final query = '''
      SELECT ?person ?personLabel ?image WHERE {
        ?person rdfs:label "$name"@en.
        ?person wdt:P31 wd:Q5.
        OPTIONAL { ?person wdt:P18 ?image }
        SERVICE wikibase:label { bd:serviceParam wikibase:language "en,es". }
      }
      LIMIT 1
    ''';

    final result = await _executeSparqlQuery(query);
    
    if (result.isEmpty) {
      return {
        'nameEn': name,
        'nameEs': name,
        'imageUrl': null,
      };
    }

    final binding = result.first;
    return {
      'nameEn': binding['personLabel']?['value'] ?? name,
      'nameEs': binding['personLabel']?['value'] ?? name,
      'imageUrl': binding['image']?['value'],
    };
  }

  /// Ejecuta una query SPARQL contra Wikidata
  Future<List<Map<String, dynamic>>> _executeSparqlQuery(String query) async {
    try {
      final url = Uri.parse(_sparqlEndpoint).replace(
        queryParameters: {
          'query': query,
          'format': 'json',
        },
      );

      final response = await _client.get(
        url,
        headers: {
          'Accept': 'application/sparql-results+json',
          'User-Agent': 'CitizenshipApp/1.0',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final bindings = data['results']['bindings'] as List;
        return bindings.cast<Map<String, dynamic>>();
      } else {
        _logger.logWarning('Wikidata query failed', 
          data: {'statusCode': response.statusCode}
        );
        return [];
      }
    } catch (e) {
      _logger.logError('Error executing SPARQL query', error: e);
      return [];
    }
  }

  /// Mapeo de códigos de estado a IDs de Wikidata
  String _getStateWikidataId(String stateCode) {
    const stateIds = {
      'FL': 'Q812', // Florida
      'CA': 'Q99', // California
      'NY': 'Q1384', // New York
      'TX': 'Q1439', // Texas
      'IL': 'Q1204', // Illinois
      'PA': 'Q1400', // Pennsylvania
      'OH': 'Q1397', // Ohio
      'GA': 'Q1428', // Georgia
      'NC': 'Q1454', // North Carolina
      'MI': 'Q1166', // Michigan
      // Agregar más estados según necesites
    };
    return stateIds[stateCode] ?? 'Q812'; // Default a Florida
  }

  /// Lista de senadores actuales por estado (actualizar manualmente)
  List<String> _getSenatorsByState(String stateCode) {
    const senators = {
      'FL': ['Marco Rubio', 'Rick Scott'],
      'CA': ['Alex Padilla', 'Laphonza Butler'],
      'NY': ['Chuck Schumer', 'Kirsten Gillibrand'],
      'TX': ['John Cornyn', 'Ted Cruz'],
      // Agregar más estados según necesites
    };
    return senators[stateCode] ?? ['Unknown', 'Unknown'];
  }

  void dispose() {
    _client.close();
  }
}
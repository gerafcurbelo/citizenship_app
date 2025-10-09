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

      _logger.logInfo('Federal officials fetched', data: {
        'president': president['nameEn'],
        'vicePresident': vicePresident['nameEn'],
        'speaker': speakerHouse['nameEn'],
        'chiefJustice': chiefJustice['nameEn'],
      });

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
    _logger.logInfo('Fetching current official', data: {'positionId': positionId});
    
    final query = '''
      SELECT ?person ?personLabel ?image ?party ?partyLabel ?startTime WHERE {
        ?person p:P39 ?statement.
        ?statement ps:P39 wd:$positionId.
        ?statement pq:P580 ?startTime.
        FILTER NOT EXISTS { ?statement pq:P582 ?endTime }
        OPTIONAL { ?person wdt:P18 ?image }
        OPTIONAL { ?person wdt:P102 ?party. }
        SERVICE wikibase:label { bd:serviceParam wikibase:language "en,es". }
      }
      ORDER BY DESC(?startTime)
      LIMIT 1
    ''';

    final result = await _executeSparqlQuery(query, 'getCurrentOfficial');
    
    if (result.isEmpty) {
      _logger.logWarning('No official found for position', data: {'positionId': positionId});
      return {
        'nameEn': 'Unknown',
        'nameEs': 'Desconocido',
        'imageUrl': null,
        'party': null,
      };
    }

    final binding = result.first;
    final officialData = {
      'nameEn': binding['personLabel']?['value'] ?? 'Unknown',
      'nameEs': binding['personLabel']?['value'] ?? 'Desconocido',
      'imageUrl': binding['image']?['value'],
      'party': binding['partyLabel']?['value'],
    };
    
    _logger.logInfo('Official found', data: {
      'positionId': positionId,
      'name': officialData['nameEn']
    });
    
    return officialData;
  }

  /// Obtiene el gobernador actual de un estado
  Future<Map<String, dynamic>> _getStateGovernor(String stateId) async {
    _logger.logInfo('Fetching state governor', data: {'stateId': stateId});
    
    final query = '''
      SELECT ?person ?personLabel ?image WHERE {
        ?person wdt:P39 ?position.
        ?position wdt:P279* wd:Q889821.
        ?position wdt:P1001 wd:$stateId.
        FILTER NOT EXISTS { ?person wdt:P582 ?endTime }
        OPTIONAL { ?person wdt:P18 ?image }
        SERVICE wikibase:label { bd:serviceParam wikibase:language "en,es". }
      }
      LIMIT 1
    ''';

    final result = await _executeSparqlQuery(query, 'getStateGovernor');
    
    if (result.isEmpty) {
      _logger.logWarning('No governor found', data: {'stateId': stateId});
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
    _logger.logInfo('Fetching state capital', data: {'stateId': stateId});
    
    final query = '''
      SELECT ?capital ?capitalLabel WHERE {
        wd:$stateId wdt:P36 ?capital.
        SERVICE wikibase:label { bd:serviceParam wikibase:language "en,es". }
      }
      LIMIT 1
    ''';

    final result = await _executeSparqlQuery(query, 'getStateCapital');
    
    if (result.isEmpty) {
      _logger.logWarning('No capital found', data: {'stateId': stateId});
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
    _logger.logInfo('Fetching person by name', data: {'name': name});
    
    final query = '''
      SELECT ?person ?personLabel ?image WHERE {
        ?person rdfs:label "$name"@en.
        ?person wdt:P31 wd:Q5.
        OPTIONAL { ?person wdt:P18 ?image }
        SERVICE wikibase:label { bd:serviceParam wikibase:language "en,es". }
      }
      LIMIT 1
    ''';

    final result = await _executeSparqlQuery(query, 'getPersonByName');
    
    if (result.isEmpty) {
      _logger.logWarning('Person not found', data: {'name': name});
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
  Future<List<Map<String, dynamic>>> _executeSparqlQuery(
    String query, 
    String callerMethod,
  ) async {
    try {
      _logger.logInfo('Executing SPARQL query', data: {
        'method': callerMethod,
        'queryPreview': query.substring(0, query.length > 100 ? 100 : query.length)
      });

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
      ).timeout(const Duration(seconds: 30)); // Aumentado a 30 segundos

      _logger.logInfo('SPARQL response received', data: {
        'method': callerMethod,
        'statusCode': response.statusCode,
        'bodyLength': response.body.length,
      });

      if (response.statusCode == 200) {
        try {
          final data = json.decode(response.body);
          
          // Validar estructura de respuesta
          if (data['results'] == null || data['results']['bindings'] == null) {
            _logger.logError('Invalid Wikidata response structure', data: {
              'method': callerMethod,
              'responseKeys': data.keys.toList(),
            });
            return [];
          }
          
          final bindings = data['results']['bindings'] as List;
          
          _logger.logInfo('SPARQL query successful', data: {
            'method': callerMethod,
            'resultsCount': bindings.length,
          });
          
          return bindings.cast<Map<String, dynamic>>();
        } catch (parseError, parseStackTrace) {
          _logger.logError('Error parsing Wikidata response', 
            error: parseError,
            stackTrace: parseStackTrace,
            data: {
              'method': callerMethod,
              'responseBody': response.body.substring(0, response.body.length > 500 ? 500 : response.body.length),
            }
          );
          return [];
        }
      } else {
        _logger.logError('Wikidata query failed', data: {
          'method': callerMethod,
          'statusCode': response.statusCode,
          'responseBody': response.body,
        });
        return [];
      }
    } on http.ClientException catch (e, stackTrace) {
      _logger.logError('HTTP client error executing SPARQL query', 
        error: e,
        stackTrace: stackTrace,
        data: {'method': callerMethod}
      );
      return [];
    } catch (e, stackTrace) {
      _logger.logError('Error executing SPARQL query', 
        error: e,
        stackTrace: stackTrace,
        data: {'method': callerMethod}
      );
      return [];
    }
  }

  /// Mapeo de códigos de estado a IDs de Wikidata
  String _getStateWikidataId(String stateCode) {
    const stateIds = {
      'AL': 'Q173', 'AK': 'Q797', 'AZ': 'Q816', 'AR': 'Q1612',
      'CA': 'Q99', 'CO': 'Q1261', 'CT': 'Q779', 'DE': 'Q1393',
      'FL': 'Q812', 'GA': 'Q1428', 'HI': 'Q782', 'ID': 'Q1221',
      'IL': 'Q1204', 'IN': 'Q1415', 'IA': 'Q1546', 'KS': 'Q1558',
      'KY': 'Q1603', 'LA': 'Q1588', 'ME': 'Q724', 'MD': 'Q1391',
      'MA': 'Q771', 'MI': 'Q1166', 'MN': 'Q1527', 'MS': 'Q1494',
      'MO': 'Q1581', 'MT': 'Q1212', 'NE': 'Q1553', 'NV': 'Q1227',
      'NH': 'Q759', 'NJ': 'Q1408', 'NM': 'Q1522', 'NY': 'Q1384',
      'NC': 'Q1454', 'ND': 'Q1207', 'OH': 'Q1397', 'OK': 'Q1649',
      'OR': 'Q824', 'PA': 'Q1400', 'RI': 'Q1387', 'SC': 'Q1456',
      'SD': 'Q1211', 'TN': 'Q1509', 'TX': 'Q1439', 'UT': 'Q829',
      'VT': 'Q16551', 'VA': 'Q1370', 'WA': 'Q1223', 'WV': 'Q1371',
      'WI': 'Q1537', 'WY': 'Q1214',
    };
    
    final id = stateIds[stateCode];
    if (id == null) {
      _logger.logWarning('Unknown state code', data: {'stateCode': stateCode});
    }
    return id ?? 'Q812'; // Default a Florida
  }

  /// Lista de senadores actuales por estado (actualizar manualmente)
  /// Actualizado a Octubre 2025
  List<String> _getSenatorsByState(String stateCode) {
    const senators = {
      'AL': ['Tommy Tuberville', 'Katie Britt'],
      'AK': ['Lisa Murkowski', 'Dan Sullivan'],
      'AZ': ['Mark Kelly', 'Kyrsten Sinema'],
      'AR': ['John Boozman', 'Tom Cotton'],
      'CA': ['Alex Padilla', 'Laphonza Butler'],
      'CO': ['Michael Bennet', 'John Hickenlooper'],
      'CT': ['Richard Blumenthal', 'Chris Murphy'],
      'DE': ['Tom Carper', 'Chris Coons'],
      'FL': ['Marco Rubio', 'Rick Scott'],
      'GA': ['Jon Ossoff', 'Raphael Warnock'],
      'HI': ['Brian Schatz', 'Mazie Hirono'],
      'ID': ['Mike Crapo', 'Jim Risch'],
      'IL': ['Dick Durbin', 'Tammy Duckworth'],
      'IN': ['Todd Young', 'Mike Braun'],
      'IA': ['Chuck Grassley', 'Joni Ernst'],
      'KS': ['Jerry Moran', 'Roger Marshall'],
      'KY': ['Mitch McConnell', 'Rand Paul'],
      'LA': ['Bill Cassidy', 'John Kennedy'],
      'ME': ['Susan Collins', 'Angus King'],
      'MD': ['Ben Cardin', 'Chris Van Hollen'],
      'MA': ['Elizabeth Warren', 'Ed Markey'],
      'MI': ['Debbie Stabenow', 'Gary Peters'],
      'MN': ['Amy Klobuchar', 'Tina Smith'],
      'MS': ['Roger Wicker', 'Cindy Hyde-Smith'],
      'MO': ['Josh Hawley', 'Eric Schmitt'],
      'MT': ['Jon Tester', 'Steve Daines'],
      'NE': ['Deb Fischer', 'Pete Ricketts'],
      'NV': ['Catherine Cortez Masto', 'Jacky Rosen'],
      'NH': ['Jeanne Shaheen', 'Maggie Hassan'],
      'NJ': ['Bob Menendez', 'Cory Booker'],
      'NM': ['Martin Heinrich', 'Ben Ray Luján'],
      'NY': ['Chuck Schumer', 'Kirsten Gillibrand'],
      'NC': ['Thom Tillis', 'Ted Budd'],
      'ND': ['John Hoeven', 'Kevin Cramer'],
      'OH': ['Sherrod Brown', 'J. D. Vance'],
      'OK': ['James Lankford', 'Markwayne Mullin'],
      'OR': ['Ron Wyden', 'Jeff Merkley'],
      'PA': ['Bob Casey', 'John Fetterman'],
      'RI': ['Jack Reed', 'Sheldon Whitehouse'],
      'SC': ['Lindsey Graham', 'Tim Scott'],
      'SD': ['John Thune', 'Mike Rounds'],
      'TN': ['Marsha Blackburn', 'Bill Hagerty'],
      'TX': ['John Cornyn', 'Ted Cruz'],
      'UT': ['Mike Lee', 'Mitt Romney'],
      'VT': ['Bernie Sanders', 'Peter Welch'],
      'VA': ['Mark Warner', 'Tim Kaine'],
      'WA': ['Patty Murray', 'Maria Cantwell'],
      'WV': ['Joe Manchin', 'Shelley Moore Capito'],
      'WI': ['Ron Johnson', 'Tammy Baldwin'],
      'WY': ['John Barrasso', 'Cynthia Lummis'],
    };
    
    return senators[stateCode] ?? ['Unknown', 'Unknown'];
  }

  void dispose() {
    _client.close();
  }
}
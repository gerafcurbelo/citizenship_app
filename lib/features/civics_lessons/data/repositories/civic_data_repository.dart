// lib/features/civics_lessons/data/repositories/civic_data_repository.dart

import 'dart:convert';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/errors/exceptions.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

/// Repositorio para obtener información de representantes locales
/// usando la Google Civic Information API
class CivicDataRepository {
  final String _apiKey;
  final LoggerService _logger;
  final http.Client _client;
  final String _baseUrl =
      'https://civicinfo.googleapis.com/civicinfo/v2/representatives';

  /// Timeout para las peticiones HTTP
  final Duration timeout;

  CivicDataRepository({
    required String apiKey,
    required LoggerService logger,
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  })  : _apiKey = apiKey,
        _logger = logger,
        _client = client ?? http.Client();

  /// 🆕 Obtiene los representantes oficiales por dirección completa
  /// 
  /// [address] Dirección completa (ej: "1600 Pennsylvania Avenue NW, Washington, DC 20500")
  /// 
  /// Returns [Right(Map<String, String>)] con los oficiales encontrados
  /// Returns [Left(NetworkFailure)] si hay error de red
  /// Returns [Left(DataFailure)] si no se encuentran oficiales
  Future<Either<Failure, Map<String, String>>> getOfficialsByAddress(
    String address,
  ) async {
    if (address.isEmpty) {
      _logger.logWarning('Empty address provided');
      return const Left(DataFailure(
        message: 'Por favor ingresa una dirección válida',
        code: 'empty-address',
      ));
    }

    // Encode la dirección para la URL
    final encodedAddress = Uri.encodeComponent(address);
    final url = Uri.parse('$_baseUrl?key=$_apiKey&address=$encodedAddress');
    
    _logger.logInfo('Fetching officials from Civic API', data: {
      'address': address,
    });

    try {
      final response = await _client.get(url).timeout(
        timeout,
        onTimeout: () {
          throw NetworkException.timeout();
        },
      );

      _logger.logInfo('Civic API response received', data: {
        'statusCode': response.statusCode,
      });

      if (response.statusCode == 200) {
        return _parseOfficials(response.body, address);
      } else if (response.statusCode == 400) {
        _logger.logWarning('Bad request to Civic API', data: {
          'statusCode': response.statusCode,
          'body': response.body,
        });
        return const Left(DataFailure(
          message: 'No se pudo encontrar información para esa dirección',
          code: 'invalid-address',
        ));
      } else if (response.statusCode == 403) {
        _logger.logError('Civic API authentication failed', data: {
          'statusCode': response.statusCode,
        });
        return const Left(ServerFailure(
          message: 'Error de autenticación con el servicio externo',
          code: 'api-auth-error',
        ));
      } else {
        _logger.logError('Civic API error', data: {
          'statusCode': response.statusCode,
          'body': response.body,
        });
        return Left(ServerFailure(
          message: 'Error del servidor: ${response.statusCode}',
          code: 'server-error',
        ));
      }
    } on SocketException catch (e, stackTrace) {
      _logger.logError(
        'Network error calling Civic API',
        error: e,
        stackTrace: stackTrace,
      );
      return const Left(NetworkFailure(
        message: 'No hay conexión a Internet',
        code: 'no-connection',
      ));
    } on http.ClientException catch (e, stackTrace) {
      _logger.logError(
        'HTTP client error calling Civic API',
        error: e,
        stackTrace: stackTrace,
      );
      return const Left(NetworkFailure(
        message: 'Error de conexión',
        code: 'connection-error',
      ));
    } on NetworkException catch (e, stackTrace) {
      _logger.logError(
        'Timeout calling Civic API',
        error: e,
        stackTrace: stackTrace,
      );
      return const Left(NetworkFailure(
        message: 'La solicitud tardó demasiado tiempo',
        code: 'timeout',
      ));
    } on FormatException catch (e, stackTrace) {
      _logger.logError(
        'JSON parsing error from Civic API',
        error: e,
        stackTrace: stackTrace,
      );
      return const Left(DataFailure(
        message: 'Error al procesar la respuesta del servidor',
        code: 'parsing-error',
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error calling Civic API',
        error: e,
        stackTrace: stackTrace,
      );
      return const Left(DataFailure(
        message: 'Error inesperado al obtener los representantes',
      ));
    }
  }

  /// ✅ Mantener compatibilidad: Obtiene los representantes oficiales por código postal
  /// 
  /// [zipCode] Código postal de 5 dígitos
  /// 
  /// Returns [Right(Map<String, String>)] con los oficiales encontrados
  /// Returns [Left(NetworkFailure)] si hay error de red
  /// Returns [Left(DataFailure)] si no se encuentran oficiales
  Future<Either<Failure, Map<String, String>>> getOfficialsByZip(
    String zipCode,
  ) async {
    // Validar formato del zip code
    if (zipCode.length != 5 || !RegExp(r'^\d{5}$').hasMatch(zipCode)) {
      _logger.logWarning('Invalid zip code format', data: {'zipCode': zipCode});
      return const Left(DataFailure(
        message: 'Por favor ingresa un código postal válido de 5 dígitos',
        code: 'invalid-zip-code',
      ));
    }

    // Reutilizar el método de dirección completa
    return getOfficialsByAddress(zipCode);
  }

  /// Parsea la respuesta JSON y extrae los oficiales relevantes
  /// 🔧 Mejorado para extraer más representantes
  Either<Failure, Map<String, String>> _parseOfficials(
    String responseBody,
    String address,
  ) {
    try {
      final data = jsonDecode(responseBody) as Map<String, dynamic>;
      final officials = <String, String>{};

      final officeList = data['offices'] as List? ?? [];
      final officialList = data['officials'] as List? ?? [];

      if (officeList.isEmpty || officialList.isEmpty) {
        _logger.logWarning('No officials found in response');
        return const Left(DataFailure(
          message: 'No se encontraron representantes para esa dirección',
          code: 'no-officials-found',
        ));
      }

      for (var office in officeList) {
        final officeName = (office['name'] as String).toLowerCase();
        final officialIndices = office['officialIndices'] as List;

        if (officialIndices.isEmpty) continue;

        // 🆕 Presidente de EE.UU.
        if (officeName.contains('president of the united states')) {
          final officialIndex = officialIndices.first as int;
          if (officialIndex < officialList.length) {
            officials['president'] =
                officialList[officialIndex]['name'] as String;
          }
        }
        // 🆕 Vicepresidente de EE.UU.
        else if (officeName.contains('vice president of the united states')) {
          final officialIndex = officialIndices.first as int;
          if (officialIndex < officialList.length) {
            officials['vice_president'] =
                officialList[officialIndex]['name'] as String;
          }
        }
        // Senadores de EE.UU.
        else if (officeName.contains('united states senator')) {
          for (int i = 0; i < officialIndices.length; i++) {
            final officialIndex = officialIndices[i] as int;
            if (officialIndex < officialList.length) {
              officials['us_senator_${i + 1}'] =
                  officialList[officialIndex]['name'] as String;
            }
          }
        }
        // Representante de EE.UU.
        else if (officeName.contains('united states representative')) {
          final officialIndex = officialIndices.first as int;
          if (officialIndex < officialList.length) {
            officials['us_representative'] =
                officialList[officialIndex]['name'] as String;
          }
        }
        // Gobernador
        else if (officeName.startsWith('governor')) {
          final officialIndex = officialIndices.first as int;
          if (officialIndex < officialList.length) {
            officials['governor'] =
                officialList[officialIndex]['name'] as String;
          }
        }
        // 🆕 Alcalde (Mayor)
        else if (officeName.contains('mayor')) {
          final officialIndex = officialIndices.first as int;
          if (officialIndex < officialList.length) {
            officials['mayor'] =
                officialList[officialIndex]['name'] as String;
          }
        }
      }

      if (officials.isEmpty) {
        _logger.logWarning('No relevant officials found');
        return const Left(DataFailure(
          message: 'No se encontraron representantes relevantes',
          code: 'no-relevant-officials',
        ));
      }

      _logger.logInfo('Officials parsed successfully', data: {
        'officialsCount': officials.length,
        'officials': officials,
      });

      _logger.logEvent('officials_fetched', parameters: {
        'count': officials.length,
      });

      return Right(officials);
    } catch (e, stackTrace) {
      _logger.logError(
        'Error parsing officials data',
        error: e,
        stackTrace: stackTrace,
      );
      return const Left(DataFailure(
        message: 'Error al procesar los datos de representantes',
        code: 'parsing-error',
      ));
    }
  }

  /// Cierra el cliente HTTP (importante para liberar recursos)
  void dispose() {
    _client.close();
  }
}
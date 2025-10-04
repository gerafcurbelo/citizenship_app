// lib/features/civics_lessons/data/repositories/political_officials_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/core/services/wikidata_service.dart';
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class PoliticalOfficialsRepository {
  final FirebaseFirestore _firestore;
  final WikidataService _wikidataService;
  final LoggerService _logger;
  
  static const Duration _cacheExpiration = Duration(days: 30);

  PoliticalOfficialsRepository({
    required FirebaseFirestore firestore,
    required WikidataService wikidataService,
    required LoggerService logger,
  })  : _firestore = firestore,
        _wikidataService = wikidataService,
        _logger = logger;

  /// Obtiene funcionarios federales (con caché)
  Future<Either<Failure, Map<String, dynamic>>> getFederalOfficials() async {
    try {
      final docRef = _firestore.collection('political_officials').doc('federal');
      final doc = await docRef.get();

      // Verificar caché
      if (doc.exists) {
        final data = doc.data()!;
        final expiresAt = (data['expiresAt'] as Timestamp).toDate();
        
        if (DateTime.now().isBefore(expiresAt)) {
          _logger.logInfo('Using cached federal officials');
          return Right(data['officials'] as Map<String, dynamic>);
        }
      }

      // Caché expirado o no existe - fetch de Wikidata
      _logger.logInfo('Fetching fresh federal officials from Wikidata');
      final officials = await _wikidataService.getFederalOfficials();

      // Guardar en caché
      await docRef.set({
        'officials': officials,
        'lastUpdated': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(_cacheExpiration),
        ),
      });

      return Right(officials);
    } catch (e, stackTrace) {
      _logger.logError('Error getting federal officials',
        error: e,
        stackTrace: stackTrace,
      );
      return Left(DataFailure(
        message: 'Error al obtener funcionarios federales',
      ));
    }
  }

  /// Obtiene funcionarios estatales por código de estado (con caché)
  Future<Either<Failure, Map<String, dynamic>>> getStateOfficials(
    String stateCode,
  ) async {
    try {
      final docRef = _firestore
          .collection('political_officials')
          .doc('state_$stateCode');
      final doc = await docRef.get();

      // Verificar caché
      if (doc.exists) {
        final data = doc.data()!;
        final expiresAt = (data['expiresAt'] as Timestamp).toDate();
        
        if (DateTime.now().isBefore(expiresAt)) {
          _logger.logInfo('Using cached state officials', 
            data: {'state': stateCode}
          );
          return Right(data['officials'] as Map<String, dynamic>);
        }
      }

      // Caché expirado o no existe - fetch de Wikidata
      _logger.logInfo('Fetching fresh state officials from Wikidata',
        data: {'state': stateCode}
      );
      final officials = await _wikidataService.getStateOfficials(stateCode);

      // Guardar en caché
      await docRef.set({
        'stateCode': stateCode,
        'officials': officials,
        'lastUpdated': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(_cacheExpiration),
        ),
      });

      return Right(officials);
    } catch (e, stackTrace) {
      _logger.logError('Error getting state officials',
        error: e,
        stackTrace: stackTrace,
        data: {'state': stateCode},
      );
      return Left(DataFailure(
        message: 'Error al obtener funcionarios estatales',
      ));
    }
  }

  /// Fuerza la actualización del caché (útil para admin)
  Future<void> refreshCache({String? stateCode}) async {
    try {
      if (stateCode == null) {
        // Refrescar federal
        final officials = await _wikidataService.getFederalOfficials();
        await _firestore.collection('political_officials').doc('federal').set({
          'officials': officials,
          'lastUpdated': FieldValue.serverTimestamp(),
          'expiresAt': Timestamp.fromDate(
            DateTime.now().add(_cacheExpiration),
          ),
        });
      } else {
        // Refrescar estado específico
        final officials = await _wikidataService.getStateOfficials(stateCode);
        await _firestore
            .collection('political_officials')
            .doc('state_$stateCode')
            .set({
          'stateCode': stateCode,
          'officials': officials,
          'lastUpdated': FieldValue.serverTimestamp(),
          'expiresAt': Timestamp.fromDate(
            DateTime.now().add(_cacheExpiration),
          ),
        });
      }
      
      _logger.logInfo('Cache refreshed successfully',
        data: {'stateCode': stateCode ?? 'federal'}
      );
    } catch (e, stackTrace) {
      _logger.logError('Error refreshing cache',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }
}
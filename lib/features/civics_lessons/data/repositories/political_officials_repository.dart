// lib/features/civics_lessons/data/repositories/political_officials_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/core/services/hardcoded_officials_service.dart';
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:citizenship_app/core/errors/failures.dart';

/// ✅ OPTIMIZADO: Repositorio con caché multinivel (memoria → Firestore → hardcoded)
/// 
/// Niveles de caché:
/// 1. Memoria (1 hora) - Más rápido, 0 lecturas Firestore
/// 2. Firestore (30 días) - Rápido, compartido entre sesiones
/// 3. HardcodedService - Fuente original de datos
class PoliticalOfficialsRepository {
  final FirebaseFirestore _firestore;
  final HardcodedOfficialsService _hardcodedService;
  final LoggerService _logger;
  
  // Configuración de expiración
  static const Duration _firestoreCacheExpiration = Duration(days: 30);
  static const Duration _memoryCacheExpiration = Duration(hours: 1);
  
  // ✅ NUEVO: Caché en memoria (NIVEL 1)
  Map<String, dynamic>? _federalCache;
  DateTime? _federalCacheTime;
  
  final Map<String, Map<String, dynamic>> _stateCache = {};
  final Map<String, DateTime> _stateCacheTime = {};

  PoliticalOfficialsRepository({
    required FirebaseFirestore firestore,
    required HardcodedOfficialsService hardcodedService,
    required LoggerService logger,
  })  : _firestore = firestore,
        _hardcodedService = hardcodedService,
        _logger = logger;

  /// ✅ OPTIMIZADO: Obtiene funcionarios federales con caché multinivel
  Future<Either<Failure, Map<String, dynamic>>> getFederalOfficials() async {
    try {
      // 🚀 NIVEL 1: Verificar caché en memoria (más rápido)
      if (_isMemoryCacheValid(_federalCacheTime)) {
        _logger.logInfo('✅ Using federal officials from MEMORY cache');
        return Right(_federalCache!);
      }

      // 💾 NIVEL 2: Verificar caché en Firestore
      final docRef = _firestore.collection('political_officials').doc('federal');
      
      // Intentar obtener desde caché local de Firestore primero
      try {
        final cachedDoc = await docRef.get(const GetOptions(source: Source.cache));
        if (cachedDoc.exists && _isFirestoreCacheValid(cachedDoc.data()!)) {
          final officials = cachedDoc.data()!['officials'] as Map<String, dynamic>;
          _updateMemoryCache(officials, isFederal: true);
          _logger.logInfo('✅ Using federal officials from FIRESTORE cache (local)');
          return Right(officials);
        }
      } catch (e) {
        _logger.logInfo('ℹ️ No local Firestore cache, checking server...');
      }

      // Verificar en servidor Firestore
      final serverDoc = await docRef.get(const GetOptions(source: Source.server));
      if (serverDoc.exists && _isFirestoreCacheValid(serverDoc.data()!)) {
        final officials = serverDoc.data()!['officials'] as Map<String, dynamic>;
        _updateMemoryCache(officials, isFederal: true);
        _logger.logInfo('✅ Using federal officials from FIRESTORE cache (server)');
        return Right(officials);
      }

      // 📋 NIVEL 3: Obtener desde hardcoded service (fuente original)
      _logger.logInfo('🔄 Fetching federal officials from hardcoded data');
      final officials = await _hardcodedService.getFederalOfficials();

      // Guardar en Firestore (async, no bloqueante)
      _updateFirestoreCache(docRef, officials).catchError((e) {
        _logger.logWarning('Failed to update Firestore cache', 
          data: {'error': e.toString()}
        );
      });

      // Actualizar memoria
      _updateMemoryCache(officials, isFederal: true);

      return Right(officials);
      
    } catch (e, stackTrace) {
      _logger.logError('Error getting federal officials', 
        error: e, 
        stackTrace: stackTrace
      );
      return Left(DataFailure(message: 'Error al obtener funcionarios federales'));
    }
  }

  /// ✅ OPTIMIZADO: Obtiene funcionarios estatales con caché multinivel
  Future<Either<Failure, Map<String, dynamic>>> getStateOfficials(String stateCode) async {
    try {
      // 🚀 NIVEL 1: Verificar caché en memoria
      if (_isMemoryCacheValid(_stateCacheTime[stateCode])) {
        _logger.logInfo('✅ Using state officials from MEMORY cache', 
          data: {'state': stateCode}
        );
        return Right(_stateCache[stateCode]!);
      }

      // 💾 NIVEL 2: Verificar caché en Firestore
      final docRef = _firestore.collection('political_officials').doc('state_$stateCode');
      
      // Intentar caché local primero
      try {
        final cachedDoc = await docRef.get(const GetOptions(source: Source.cache));
        if (cachedDoc.exists && _isFirestoreCacheValid(cachedDoc.data()!)) {
          final officials = cachedDoc.data()!['officials'] as Map<String, dynamic>;
          _updateMemoryCache(officials, stateCode: stateCode);
          _logger.logInfo('✅ Using state officials from FIRESTORE cache (local)', 
            data: {'state': stateCode}
          );
          return Right(officials);
        }
      } catch (e) {
        _logger.logInfo('ℹ️ No local Firestore cache for state, checking server...', 
          data: {'state': stateCode}
        );
      }

      // Verificar servidor
      final serverDoc = await docRef.get(const GetOptions(source: Source.server));
      if (serverDoc.exists && _isFirestoreCacheValid(serverDoc.data()!)) {
        final officials = serverDoc.data()!['officials'] as Map<String, dynamic>;
        _updateMemoryCache(officials, stateCode: stateCode);
        _logger.logInfo('✅ Using state officials from FIRESTORE cache (server)', 
          data: {'state': stateCode}
        );
        return Right(officials);
      }

      // 📋 NIVEL 3: Obtener desde hardcoded service
      _logger.logInfo('🔄 Fetching state officials from hardcoded data', 
        data: {'state': stateCode}
      );
      final officials = await _hardcodedService.getStateOfficials(stateCode);

      // Guardar en Firestore (async, no bloqueante)
      _updateFirestoreCache(docRef, officials, stateCode: stateCode).catchError((e) {
        _logger.logWarning('Failed to update Firestore cache for state', 
          data: {'state': stateCode, 'error': e.toString()}
        );
      });

      // Actualizar memoria
      _updateMemoryCache(officials, stateCode: stateCode);

      return Right(officials);
      
    } catch (e, stackTrace) {
      _logger.logError('Error getting state officials', 
        error: e, 
        stackTrace: stackTrace, 
        data: {'state': stateCode}
      );
      return Left(DataFailure(message: 'Error al obtener funcionarios estatales'));
    }
  }

  // ========================================================================
  // MÉTODOS PRIVADOS DE CACHÉ
  // ========================================================================

  /// Verifica si el caché en memoria es válido
  bool _isMemoryCacheValid(DateTime? cacheTime) {
    if (cacheTime == null) return false;
    return DateTime.now().difference(cacheTime) < _memoryCacheExpiration;
  }

  /// Verifica si el caché de Firestore es válido
  bool _isFirestoreCacheValid(Map<String, dynamic> data) {
    final expiresAt = (data['expiresAt'] as Timestamp?)?.toDate();
    if (expiresAt == null) return false;
    return DateTime.now().isBefore(expiresAt);
  }

  /// Actualiza el caché en memoria
  void _updateMemoryCache(
    Map<String, dynamic> officials, {
    bool isFederal = false,
    String? stateCode,
  }) {
    final now = DateTime.now();
    
    if (isFederal) {
      _federalCache = officials;
      _federalCacheTime = now;
      _logger.logInfo('💾 Federal officials cached in memory');
    } else if (stateCode != null) {
      _stateCache[stateCode] = officials;
      _stateCacheTime[stateCode] = now;
      _logger.logInfo('💾 State officials cached in memory', 
        data: {'state': stateCode}
      );
    }
  }

  /// Actualiza el caché en Firestore (async, no bloqueante)
  Future<void> _updateFirestoreCache(
    DocumentReference docRef,
    Map<String, dynamic> officials, {
    String? stateCode,
  }) async {
    final data = {
      'officials': officials,
      'lastUpdated': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(
        DateTime.now().add(_firestoreCacheExpiration)
      ),
      'source': 'hardcoded',
    };

    if (stateCode != null) {
      data['stateCode'] = stateCode;
    }

    await docRef.set(data, SetOptions(merge: true));
    
    _logger.logInfo('💾 Officials saved to Firestore cache', 
      data: {'type': stateCode != null ? 'state' : 'federal'}
    );
  }

  /// ✅ NUEVO: Limpia el caché (útil para testing o forzar refresh)
  void clearCache() {
    _federalCache = null;
    _federalCacheTime = null;
    _stateCache.clear();
    _stateCacheTime.clear();
    _logger.logInfo('🧹 Political officials cache cleared');
  }

  /// ✅ NUEVO: Pre-carga funcionarios para un estado específico
  /// Útil para pre-cargar datos en background
  Future<void> precacheForState(String stateCode) async {
    _logger.logInfo('🔄 Pre-caching officials for state', 
      data: {'state': stateCode}
    );
    
    // Cargar ambos en paralelo
    await Future.wait([
      getFederalOfficials(),
      getStateOfficials(stateCode),
    ]);
    
    _logger.logInfo('✅ Pre-caching completed', 
      data: {'state': stateCode}
    );
  }

  /// ✅ NUEVO: Obtiene estadísticas del caché (para debugging)
  Map<String, dynamic> getCacheStats() {
    return {
      'federalCached': _federalCache != null,
      'federalCacheAge': _federalCacheTime != null
          ? DateTime.now().difference(_federalCacheTime!).inMinutes
          : null,
      'statesCached': _stateCache.length,
      'statesCachedList': _stateCache.keys.toList(),
    };
  }
}
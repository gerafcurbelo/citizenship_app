// lib/core/services/logger_service.dart

import 'package:flutter/foundation.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Servicio centralizado de logging para toda la aplicación
abstract class LoggerService {
  /// Log de información general
  void logInfo(String message, {Map<String, dynamic>? data});

  /// Log de advertencias
  void logWarning(String message, {Map<String, dynamic>? data});

  /// Log de errores
  void logError(
    String message, {
    dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
    bool fatal = false,
  });

  /// Log de eventos de analytics
  void logEvent(String eventName, {Map<String, dynamic>? parameters});

  /// Log de navegación entre pantallas
  void logScreenView(String screenName, {String? screenClass});

  /// Establece el ID del usuario para tracking
  void setUserId(String? userId);

  /// Establece propiedades personalizadas del usuario
  void setUserProperty(String name, String? value);
}

/// Implementación del logger usando Firebase
class FirebaseLoggerService implements LoggerService {
  final FirebaseAnalytics? _analytics;
  final FirebaseCrashlytics? _crashlytics;
  final bool enableConsoleLogging;

  FirebaseLoggerService({
    FirebaseAnalytics? analytics,
    FirebaseCrashlytics? crashlytics,
    this.enableConsoleLogging = true,
  })  : _analytics = analytics ?? FirebaseAnalytics.instance,
        _crashlytics = crashlytics ?? FirebaseCrashlytics.instance;

  @override
  void logInfo(String message, {Map<String, dynamic>? data}) {
    if (enableConsoleLogging) {
      debugPrint('ℹ️ INFO: $message ${data != null ? '- Data: $data' : ''}');
    }

    // En producción, podrías enviar esto a un servicio de logging
    if (kReleaseMode && data != null) {
      _crashlytics?.log('INFO: $message - ${data.toString()}');
    }
  }

  @override
  void logWarning(String message, {Map<String, dynamic>? data}) {
    if (enableConsoleLogging) {
      debugPrint('⚠️ WARNING: $message ${data != null ? '- Data: $data' : ''}');
    }

    _crashlytics?.log('WARNING: $message - ${data?.toString() ?? ''}');
  }

  @override
  void logError(
    String message, {
    dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
    bool fatal = false,
  }) {
    if (enableConsoleLogging) {
      debugPrint('❌ ERROR: $message');
      if (error != null) debugPrint('   Error: $error');
      if (data != null) debugPrint('   Data: $data');
      if (stackTrace != null) debugPrint('   StackTrace: $stackTrace');
    }

    // Registrar en Crashlytics
    _crashlytics?.log('ERROR: $message - ${data?.toString() ?? ''}');

    if (error != null) {
      _crashlytics?.recordError(
        error,
        stackTrace,
        reason: message,
        fatal: fatal,
        information: data?.entries.map((e) => '${e.key}: ${e.value}').toList() ?? [],
      );
    }
  }

  @override
  void logEvent(String eventName, {Map<String, dynamic>? parameters}) {
    if (enableConsoleLogging) {
      debugPrint('📊 EVENT: $eventName ${parameters != null ? '- Params: $parameters' : ''}');
    }

    // Convertir valores a tipos aceptados por Firebase Analytics
    final Map<String, Object>? cleanParams = parameters?.map((key, value) {
  // Convertimos el valor a un tipo aceptado por Firebase Analytics
  if (value is bool) {
    // 👇 SE CONVIERTE EL BOOLEANO A STRING
    return MapEntry(key, value.toString() as Object); 
  }
  if (value is String || value is num) { // num incluye int y double
    return MapEntry(key, value as Object);
  }
  // Para cualquier otro tipo, lo convertimos a String
  return MapEntry(key, value.toString() as Object);
});

    _analytics?.logEvent(
      name: eventName,
      parameters: cleanParams,
    );
  }

  @override
  void logScreenView(String screenName, {String? screenClass}) {
    if (enableConsoleLogging) {
      debugPrint('📱 SCREEN: $screenName ${screenClass != null ? '($screenClass)' : ''}');
    }

    _analytics?.logScreenView(
      screenName: screenName,
      screenClass: screenClass ?? screenName,
    );
  }

  @override
  void setUserId(String? userId) {
    if (enableConsoleLogging) {
      debugPrint('👤 USER_ID: $userId');
    }

    _analytics?.setUserId(id: userId);
    _crashlytics?.setUserIdentifier(userId ?? '');
  }

  @override
  void setUserProperty(String name, String? value) {
    if (enableConsoleLogging) {
      debugPrint('🏷️ USER_PROPERTY: $name = $value');
    }

    _analytics?.setUserProperty(name: name, value: value);
  }
}

/// Logger que solo imprime en consola (para testing)
class ConsoleLoggerService implements LoggerService {
  @override
  void logInfo(String message, {Map<String, dynamic>? data}) {
    debugPrint('ℹ️ $message ${data ?? ''}');
  }

  @override
  void logWarning(String message, {Map<String, dynamic>? data}) {
    debugPrint('⚠️ $message ${data ?? ''}');
  }

  @override
  void logError(
    String message, {
    dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
    bool fatal = false,
  }) {
    debugPrint('❌ $message\nError: $error\nStackTrace: $stackTrace\nData: $data');
  }

  @override
  void logEvent(String eventName, {Map<String, dynamic>? parameters}) {
    debugPrint('📊 Event: $eventName - $parameters');
  }

  @override
  void logScreenView(String screenName, {String? screenClass}) {
    debugPrint('📱 Screen: $screenName');
  }

  @override
  void setUserId(String? userId) {
    debugPrint('👤 UserId: $userId');
  }

  @override
  void setUserProperty(String name, String? value) {
    debugPrint('🏷️ Property: $name = $value');
  }
}
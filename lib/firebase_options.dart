// lib/firebase_options.dart

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:citizenship_app/core/errors/exceptions.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    try {
      if (kIsWeb) {
        return web;
      }
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          return android;
        case TargetPlatform.iOS:
          return ios;
        case TargetPlatform.macOS:
          throw UnsupportedError(
            'DefaultFirebaseOptions have not been configured for macOS - '
            'you can reconfigure this by running the FlutterFire CLI again.',
          );
        case TargetPlatform.windows:
          throw UnsupportedError(
            'DefaultFirebaseOptions have not been configured for Windows - '
            'you can reconfigure this by running the FlutterFire CLI again.',
          );
        case TargetPlatform.linux:
          throw UnsupportedError(
            'DefaultFirebaseOptions have not been configured for Linux - '
            'you can reconfigure this by running the FlutterFire CLI again.',
          );
        default:
          throw UnsupportedError(
            'DefaultFirebaseOptions are not supported for this platform.',
          );
      }
    } catch (e) {
      throw ConfigurationException(
        message: 'Failed to get Firebase options for current platform: $e',
        code: 'firebase-config-error',
        originalError: e,
      );
    }
  }

  /// Obtiene un valor requerido del archivo .env de forma segura
  static String _getRequiredEnvValue(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw ConfigurationException.missingKey(key);
    }
    return value;
  }

  /// Obtiene un valor opcional del archivo .env
  static String? _getOptionalEnvValue(String key) {
    return dotenv.env[key];
  }

  static FirebaseOptions get web {
    try {
      return FirebaseOptions(
        apiKey: _getRequiredEnvValue('WEB_API_KEY'),
        appId: _getRequiredEnvValue('WEB_APP_ID'),
        messagingSenderId: _getRequiredEnvValue('WEB_MESSAGING_SENDER_ID'),
        projectId: _getRequiredEnvValue('WEB_PROJECT_ID'),
        authDomain: _getRequiredEnvValue('WEB_AUTH_DOMAIN'),
        storageBucket: _getRequiredEnvValue('WEB_STORAGE_BUCKET'),
        measurementId: _getOptionalEnvValue('WEB_MEASUREMENT_ID'),
      );
    } catch (e) {
      if (e is ConfigurationException) rethrow;
      throw ConfigurationException(
        message: 'Failed to configure Firebase for Web: $e',
        code: 'web-firebase-config-error',
        originalError: e,
      );
    }
  }

  static FirebaseOptions get android {
    try {
      return FirebaseOptions(
        apiKey: _getRequiredEnvValue('ANDROID_API_KEY'),
        appId: _getRequiredEnvValue('ANDROID_APP_ID'),
        messagingSenderId: _getRequiredEnvValue('WEB_MESSAGING_SENDER_ID'),
        projectId: _getRequiredEnvValue('WEB_PROJECT_ID'),
        storageBucket: _getRequiredEnvValue('WEB_STORAGE_BUCKET'),
      );
    } catch (e) {
      if (e is ConfigurationException) rethrow;
      throw ConfigurationException(
        message: 'Failed to configure Firebase for Android: $e',
        code: 'android-firebase-config-error',
        originalError: e,
      );
    }
  }

  static FirebaseOptions get ios {
    try {
      return FirebaseOptions(
        apiKey: _getRequiredEnvValue('IOS_API_KEY'),
        appId: _getRequiredEnvValue('IOS_APP_ID'),
        messagingSenderId: _getRequiredEnvValue('WEB_MESSAGING_SENDER_ID'),
        projectId: _getRequiredEnvValue('WEB_PROJECT_ID'),
        storageBucket: _getRequiredEnvValue('WEB_STORAGE_BUCKET'),
        iosBundleId: _getRequiredEnvValue('IOS_BUNDLE_ID'),
      );
    } catch (e) {
      if (e is ConfigurationException) rethrow;
      throw ConfigurationException(
        message: 'Failed to configure Firebase for iOS: $e',
        code: 'ios-firebase-config-error',
        originalError: e,
      );
    }
  }

  /// Valida que todas las configuraciones necesarias estén presentes
  /// Útil para llamar durante el inicio de la app
  static void validateConfiguration() {
    try {
      if (kIsWeb) {
        _getRequiredEnvValue('WEB_API_KEY');
        _getRequiredEnvValue('WEB_APP_ID');
        _getRequiredEnvValue('WEB_MESSAGING_SENDER_ID');
        _getRequiredEnvValue('WEB_PROJECT_ID');
        _getRequiredEnvValue('WEB_AUTH_DOMAIN');
        _getRequiredEnvValue('WEB_STORAGE_BUCKET');
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        _getRequiredEnvValue('ANDROID_API_KEY');
        _getRequiredEnvValue('ANDROID_APP_ID');
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        _getRequiredEnvValue('IOS_API_KEY');
        _getRequiredEnvValue('IOS_APP_ID');
        _getRequiredEnvValue('IOS_BUNDLE_ID');
      }
      // Valores compartidos
      _getRequiredEnvValue('WEB_MESSAGING_SENDER_ID');
      _getRequiredEnvValue('WEB_PROJECT_ID');
      _getRequiredEnvValue('WEB_STORAGE_BUCKET');
    } catch (e) {
      throw ConfigurationException(
        message: 'Firebase configuration validation failed: $e',
        code: 'config-validation-error',
        originalError: e,
      );
    }
  }
}
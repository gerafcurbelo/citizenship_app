// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/auth/presentation/pages/login_page.dart';
import 'package:citizenship_app/features/auth/presentation/pages/complete_profile_page.dart';
import 'package:citizenship_app/features/home/presentation/pages/home_page.dart';
import 'package:citizenship_app/core/services/service_locator.dart' as di;
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 1. Cargar variables de entorno
    await dotenv.load(fileName: ".env");

    // 2. Inicializar Gemini API
    final geminiApiKey = dotenv.env['GEMINI_API_KEY'];
    if (geminiApiKey != null && geminiApiKey.isNotEmpty) {
      Gemini.init(apiKey: geminiApiKey);
    } else {
      debugPrint('⚠️ WARNING: GEMINI_API_KEY not found in .env');
    }

    // 3. Inicializar Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 4. Activar Firebase App Check (en modo DEBUG para desarrollo)
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug,
      appleProvider: AppleProvider.debug,
    );

    // 5. Inicializar Service Locator
    di.init();

    // 6. Obtener logger y registrar inicio de app
    final logger = di.sl<LoggerService>();
    logger.logInfo('App initialized successfully');
    logger.logEvent('app_start');

    // 7. Ejecutar app
    runApp(const MyApp());
  } catch (e, stackTrace) {
    debugPrint('❌ CRITICAL ERROR during app initialization: $e');
    debugPrint('Stack trace: $stackTrace');
    
    // Mostrar pantalla de error
    runApp(ErrorApp(error: e.toString()));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<AuthBloc>(),
      child: MaterialApp(
        title: 'Citizenship App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            // Estado de carga
            if (state is AuthLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // Usuario autenticado
            if (state is Authenticated) {
              // Verificar si necesita completar perfil
              final needsAddress = state.user.fullAddress == null || 
                                   state.user.fullAddress!.isEmpty;
              final needsStateCode = state.user.stateCode == null || 
                                      state.user.stateCode!.isEmpty;

              if (needsAddress || needsStateCode) {
                return CompleteProfilePage(
                  userId: state.user.uid,
                  email: state.user.email,
                  displayName: state.user.displayName,
                );
              }

              // Perfil completo - ir a Home
              return HomePage(user: state.user);
            }

            // No autenticado - mostrar login
            return const LoginPage();
          },
        ),
      ),
    );
  }
}

/// Pantalla de error para mostrar cuando la app no puede inicializarse
class ErrorApp extends StatelessWidget {
  final String error;

  const ErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 72,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Failed to Initialize App',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  error,
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Please check your configuration and try again.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
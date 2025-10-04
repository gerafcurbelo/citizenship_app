// lib/main.dart

import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/features/civics_lessons/data/repositories/civic_data_repository.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/pages/topics_page.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_questions_repository.dart' as di;
import 'package:citizenship_app/features/n400/domain/usecases/get_n400_profile.dart' as di;
import 'package:citizenship_app/features/n400/domain/usecases/personalize_questions.dart' as di;
import 'package:citizenship_app/features/n400/presentation/pages/n400_wizard_page.dart';
import 'package:citizenship_app/features/n400/presentation/pages/n400_study_page.dart';
import 'package:citizenship_app/features/n400/domain/usecases/check_wizard_completion.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/features/auth/domain/entities/user_entity.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/auth/presentation/pages/login_page.dart';
import 'package:citizenship_app/core/services/service_locator.dart' as di;
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

/// Página principal después del login
class HomePage extends StatefulWidget {
  final UserEntity user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final LoggerService _logger;
  bool _hasN400Profile = false;
  bool _isLoadingN400 = true;

  @override
  void initState() {
    super.initState();
    _logger = di.sl<LoggerService>();
    
    // Log de navegación
    _logger.logScreenView('HomePage');
    
    // Verificar si necesita código postal después de que se renderice
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && 
          (widget.user.zipCode == null || widget.user.zipCode!.isEmpty)) {
        _showZipCodeDialog(context);
      }
      
      // Verificar si tiene perfil N-400
      _checkN400Profile();
    });
  }

  Future<void> _checkN400Profile() async {
    final result = await di.sl<CheckWizardCompletion>()(widget.user.uid);
    
    result.fold(
      (failure) {
        _logger.logError('Error checking N-400 profile', data: {
          'error': failure.message,
        });
        if (mounted) {
          setState(() => _isLoadingN400 = false);
        }
      },
      (hasProfile) {
        _logger.logInfo('N-400 profile check', data: {
          'hasProfile': hasProfile,
        });
        if (mounted) {
          setState(() {
            _hasN400Profile = hasProfile;
            _isLoadingN400 = false;
          });
        }
      },
    );
  }

  void _showZipCodeDialog(BuildContext context) {
    final textController = TextEditingController();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Enter Your Zip Code'),
          content: TextField(
            controller: textController,
            keyboardType: TextInputType.number,
            maxLength: 5,
            decoration: const InputDecoration(
              hintText: "e.g., 90210",
              helperText: "Used to find your local representatives.",
            ),
          ),
          actions: [
            TextButton(
              child: const Text('SUBMIT'),
              onPressed: () {
                final zipCode = textController.text.trim();
                if (zipCode.length == 5) {
                  Navigator.of(dialogContext).pop();
                  _fetchAndSaveOfficials(context, zipCode);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a valid 5-digit zip code'),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchAndSaveOfficials(
    BuildContext context,
    String zipCode,
  ) async {
    // Mostrar diálogo de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Dialog(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 20),
                Text("Finding representatives..."),
              ],
            ),
          ),
        );
      },
    );

    try {
      _logger.logInfo('Fetching officials for zip code', data: {
        'zipCode': zipCode,
        'userId': widget.user.uid,
      });

      final civicRepo = di.sl<CivicDataRepository>();
      final result = await civicRepo.getOfficialsByZip(zipCode);

      if (!mounted) return;

      // Cerrar el diálogo de carga
      Navigator.of(context).pop();

      result.fold(
        // Error case
        (failure) {
          _logger.logWarning('Failed to fetch officials', data: {
            'zipCode': zipCode,
            'error': failure.message,
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message),
              backgroundColor: Colors.orange,
            ),
          );
        },
        // Success case
        (officials) async {
          _logger.logInfo('Officials fetched successfully', data: {
            'zipCode': zipCode,
            'officialsCount': officials.length,
          });

          // Guardar en Firestore
          final authRepo = di.sl<AuthRepository>();
          final saveResult = await authRepo.updateUserLocationData(
            widget.user.uid,
            zipCode,
            officials,
          );

          if (!mounted) return;

          saveResult.fold(
            (saveFailure) {
              _logger.logError(
                'Failed to save location data',
                data: {
                  'zipCode': zipCode,
                  'error': saveFailure.message,
                },
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(saveFailure.message)),
              );
            },
            (_) {
              _logger.logEvent('location_updated', parameters: {
                'zipCode': zipCode,
                'officialsCount': officials.length,
              });

              // Refrescar el perfil del usuario
              context.read<AuthBloc>().add(RefreshUserProfile());

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Your local representatives have been saved!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          );
        },
      );
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching officials',
        error: e,
        stackTrace: stackTrace,
        data: {'zipCode': zipCode},
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An unexpected error occurred: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${widget.user.displayName ?? 'User'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              _logger.logEvent('logout_button_pressed');
              context.read<AuthBloc>().add(SignOutRequested());
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Your Profile:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.email),
                title: Text(widget.user.email ?? 'No email'),
              ),
            ),
            if (widget.user.zipCode != null) ...[
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text('Zip Code: ${widget.user.zipCode}'),
                ),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'Your Progress:',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.school),
                title: const Text('Civics Progress'),
                trailing: Text('${widget.user.civicProgress}%'),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.assignment),
                title: const Text('Completed Topics'),
                trailing: Text('${widget.user.completedTopics.length}'),
              ),
            ),
            
            // 🆕 N-400 Profile Status Card
            Card(
              child: _isLoadingN400
                  ? const ListTile(
                      leading: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      title: Text('N-400 Interview Prep'),
                      subtitle: Text('Checking status...'),
                    )
                  : ListTile(
                      leading: Icon(
                        _hasN400Profile ? Icons.check_circle : Icons.pending,
                        color: _hasN400Profile ? Colors.green : Colors.orange,
                      ),
                      title: const Text('N-400 Interview Prep'),
                      subtitle: Text(
                        _hasN400Profile 
                          ? 'Profile completed - Ready to practice!' 
                          : 'Complete wizard to start preparing'
                      ),
                      trailing: _hasN400Profile 
                        ? const Icon(Icons.arrow_forward_ios, size: 16)
                        : null,
                      onTap: () {
                        _logger.logEvent('n400_card_tapped', parameters: {
                          'hasProfile': _hasN400Profile,
                        });
                        
                        if (_hasN400Profile) {
                          // Ir a página de estudio personalizado
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const N400StudyPage(),
                            ),
                          ).then((_) {
                            // Refrescar al volver
                            _checkN400Profile();
                            context.read<AuthBloc>().add(RefreshUserProfile());
                          });
                        } else {
                          // Ir al wizard
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const N400WizardPage(),
                            ),
                          ).then((_) {
                            // Refrescar al volver
                            _checkN400Profile();
                            context.read<AuthBloc>().add(RefreshUserProfile());
                          });
                        }
                      },
                    ),
            ),
            
            const Spacer(),
            
            // Botón de Civics (ya existe)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('Start Civics Lessons'),
              onPressed: () {
                _logger.logEvent('start_lessons_pressed');
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TopicsPage()),
                ).then((_) {
                  // Refrescar perfil al volver
                  context.read<AuthBloc>().add(RefreshUserProfile());
                });
              },
            ),
            
            // 🆕 Botón de N-400 (nuevo y destacado)
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
                side: BorderSide(
                  color: _hasN400Profile ? Colors.green : Colors.orange,
                  width: 2,
                ),
              ),
              icon: Icon(
                _hasN400Profile ? Icons.play_circle : Icons.assignment,
                color: _hasN400Profile ? Colors.green : Colors.orange,
              ),
              label: Text(
                _hasN400Profile 
                  ? 'Practice N-400 Interview' 
                  : 'Start N-400 Wizard',
                style: TextStyle(
                  color: _hasN400Profile ? Colors.green : Colors.orange,
                ),
              ),
              onPressed: _isLoadingN400 ? null : () {
                _logger.logEvent('n400_button_pressed', parameters: {
                  'hasProfile': _hasN400Profile,
                });
                
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => _hasN400Profile 
                      ? const N400StudyPage() 
                      : const N400WizardPage(),
                  ),
                ).then((_) {
                  // Refrescar al volver
                  _checkN400Profile();
                  context.read<AuthBloc>().add(RefreshUserProfile());
                });
              },
            ),

            // 🧪 Testing buttons (solo en debug mode)
            if (kDebugMode) ...[
              const SizedBox(height: 24),
              ExpansionTile(
                title: const Text('🧪 N-400 Testing'),
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      final repo = di.sl<di.N400QuestionsRepository>();
                      final result = await repo.getAllQuestions();
                      result.fold(
                        (f) => _logger.logError('Test failed', data: {'error': f.message}),
                        (q) {
                          _logger.logInfo('Test passed', data: {'count': q.length});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✅ ${q.length} preguntas cargadas'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                      );
                    },
                    child: const Text('Test: Cargar Preguntas'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final getProfile = di.sl<di.GetN400Profile>();
                      final result = await getProfile(widget.user.uid);
                      result.fold(
                        (f) {
                          _logger.logError('Test failed', data: {'error': f.message});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('❌ ${f.message}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                        (p) {
                          _logger.logInfo('Test passed', data: {'name': p.fullName});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✅ Perfil: ${p.fullName}'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                      );
                    },
                    child: const Text('Test: Ver Perfil'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final personalize = di.sl<di.PersonalizeQuestions>();
                      final result = await personalize(userId: widget.user.uid);
                      result.fold(
                        (f) {
                          _logger.logError('Test failed', data: {'error': f.message});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('❌ ${f.message}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                        (q) {
                          _logger.logInfo('Test passed', data: {'count': q.length});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✅ ${q.length} preguntas personalizadas'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          // Mostrar las primeras 3
                          for (var pq in q.take(3)) {
                            print('Q: ${pq.baseQuestion.mainQuestionEn}');
                            print('A: ${pq.personalizedAnswer}');
                            print('---');
                          }
                        },
                      );
                    },
                    child: const Text('Test: Personalizar'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> main() async {
  // Capturar errores de Flutter en modo release
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kReleaseMode) {
      // En producción, enviar a Crashlytics
      // (se configurará después cuando el logger esté disponible)
    }
  };

  try {
    // 1. Inicializar Flutter
    WidgetsFlutterBinding.ensureInitialized();

    // 2. Cargar variables de entorno
    await dotenv.load(fileName: ".env");

    // 3. Validar configuración de Firebase
    DefaultFirebaseOptions.validateConfiguration();

    // 4. Inicializar Gemini
    final geminiApiKey = dotenv.env['GEMINI_API_KEY'];
    if (geminiApiKey == null || geminiApiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY not found in .env');
    }
    Gemini.init(apiKey: geminiApiKey, enableDebugging: !kReleaseMode);

    // 5. Inicializar Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // 6. Activar Firebase App Check (en modo DEBUG para desarrollo)
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug,
      appleProvider: AppleProvider.debug,
    );

    // 7. Inicializar Service Locator (incluye Logger)
    di.init();

    // 8. Obtener logger y registrar inicio de app
    final logger = di.sl<LoggerService>();
    logger.logInfo('App initialized successfully');
    logger.logEvent('app_start');

    // 9. Ejecutar app
    runApp(const MyApp());
  } catch (e, stackTrace) {
    // Si hay un error crítico durante la inicialización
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
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) {
              return HomePage(user: state.user);
            }
            if (state is AuthLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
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
                  style: TextStyle(fontSize: 12),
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
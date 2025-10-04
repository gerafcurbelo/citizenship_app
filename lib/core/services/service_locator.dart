// lib/core/services/service_locator.dart

import 'package:citizenship_app/features/quiz/domain/usecases/check_written_answer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:get_it/get_it.dart';
import 'package:citizenship_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/features/auth/domain/usecases/get_user_profile.dart';
import 'package:citizenship_app/features/auth/domain/usecases/get_user_stream.dart';
import 'package:citizenship_app/features/auth/domain/usecases/sign_in.dart';
import 'package:citizenship_app/features/auth/domain/usecases/sign_out.dart';
import 'package:citizenship_app/features/auth/domain/usecases/sign_up.dart';
import 'package:citizenship_app/features/auth/domain/usecases/update_user_progress.dart';
import 'package:citizenship_app/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/data/repositories/civics_repository_impl.dart';
import 'package:citizenship_app/features/civics_lessons/domain/repositories/civics_repository.dart';
import 'package:citizenship_app/features/civics_lessons/domain/usecases/get_civics_questions.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/bloc/civics_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/bloc/flashcard_cubit.dart';
import 'package:citizenship_app/features/quiz/presentation/bloc/quiz_cubit.dart';
import 'package:citizenship_app/features/quiz/data/repositories/quiz_repository_impl.dart';
import 'package:citizenship_app/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:citizenship_app/features/civics_lessons/data/repositories/civic_data_repository.dart';
import 'package:citizenship_app/features/srs/domain/services/srs_service.dart';
import 'package:citizenship_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:citizenship_app/features/srs/data/repositories/srs_repository_impl.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

// 🆕 N-400 Imports
import 'package:citizenship_app/features/n400/data/repositories/n400_profile_repository_impl.dart';
import 'package:citizenship_app/features/n400/data/repositories/n400_questions_repository_impl.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_profile_repository.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_questions_repository.dart';
import 'package:citizenship_app/features/n400/domain/usecases/get_n400_profile.dart';
import 'package:citizenship_app/features/n400/domain/usecases/save_n400_profile.dart';
import 'package:citizenship_app/features/n400/domain/usecases/update_n400_profile.dart';
import 'package:citizenship_app/features/n400/domain/usecases/check_wizard_completion.dart';
import 'package:citizenship_app/features/n400/domain/usecases/get_all_n400_questions.dart';
import 'package:citizenship_app/features/n400/domain/usecases/get_questions_by_theme.dart';
import 'package:citizenship_app/features/n400/domain/usecases/get_n400_themes.dart';
import 'package:citizenship_app/features/n400/domain/usecases/personalize_questions.dart';
import 'package:citizenship_app/features/n400/domain/services/question_personalization_service.dart';
import 'package:citizenship_app/features/n400/presentation/bloc/n400_wizard_bloc.dart';
import 'package:citizenship_app/features/n400/presentation/bloc/n400_study_bloc.dart';
import 'package:citizenship_app/features/n400/presentation/bloc/n400_interview_cubit.dart';
import 'package:citizenship_app/features/n400/domain/entities/personalized_question_entity.dart';

final sl = GetIt.instance;

/// Inicializa todas las dependencias de la aplicación
/// Debe llamarse una sola vez al inicio de la app
void init() {
  // ==================== CORE SERVICES ====================
  
  // Logger Service - Servicio de logging centralizado
  sl.registerLazySingleton<LoggerService>(
    () => FirebaseLoggerService(
      analytics: sl<FirebaseAnalytics>(),
      crashlytics: sl<FirebaseCrashlytics>(),
      enableConsoleLogging: true,
    ),
  );

  // Firebase instances
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseAnalytics.instance);
  sl.registerLazySingleton(() => FirebaseCrashlytics.instance);

  // ==================== BLOCS / CUBITS ====================

  // AuthBloc - Maneja el estado de autenticación global
  sl.registerLazySingleton(() => AuthBloc(
        getUserStream: sl(),
        signIn: sl(),
        signUp: sl(),
        signOut: sl(),
        getUserProfile: sl(),
        signInWithGoogle: sl(),
        logger: sl(),
      ));

  // CivicsBloc - Maneja las preguntas de civismo
  sl.registerFactory(() => CivicsBloc(
        getCivicsQuestions: sl(),
        logger: sl(),
      ));

  // QuizCubit - Maneja el estado del quiz con SRS
  sl.registerFactory(() => QuizCubit(
        srsRepository: sl(),
        authBloc: sl(),
        checkWrittenAnswer: sl(),
        logger: sl(),
      ));

  // FlashcardCubit - Maneja el estado de las flashcards
  sl.registerFactoryParam<FlashcardCubit, Map<String, dynamic>, void>(
    (params, _) => FlashcardCubit(
      updateUserProgress: sl(),
      authBloc: sl(),
      logger: sl(),
      topic: params['topic'],
      questions: params['questions'],
      initialProgress: params['initialProgress'],
    ),
  );

  // 🆕 N400WizardBloc - Maneja el wizard de perfil N-400
  sl.registerFactory(() => N400WizardBloc(
        saveProfile: sl(),
        getProfile: sl(),
        updateProfile: sl(),
        logger: sl(),
      ));

  // 🆕 N400StudyBloc - Maneja el estudio de preguntas personalizadas
  sl.registerFactory(() => N400StudyBloc(
        personalizeQuestions: sl(),
        getThemes: sl(),
        logger: sl(),
      ));

  // 🆕 N400InterviewCubit - Maneja la simulación de entrevista
  sl.registerFactoryParam<N400InterviewCubit, List<PersonalizedQuestionEntity>, void>(
    (questions, _) => N400InterviewCubit(
      personalizationService: sl(),
      logger: sl(),
      questions: questions,
    ),
  );

  // ==================== USE CASES - AUTH ====================

  sl.registerLazySingleton(() => GetUserStream(sl()));
  sl.registerLazySingleton(() => GetUserProfile(sl()));
  sl.registerLazySingleton(() => SignIn(sl()));
  sl.registerLazySingleton(() => SignUp(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => UpdateUserProgress(sl()));

  // ==================== USE CASES - CIVICS ====================

  sl.registerLazySingleton(() => GetCivicsQuestions(sl()));

  // ==================== USE CASES - QUIZ ====================

  sl.registerLazySingleton(() => CheckWrittenAnswer(sl()));

  // ==================== USE CASES - N-400 ====================

  // 🆕 Profile Use Cases
  sl.registerLazySingleton(() => GetN400Profile(sl()));
  sl.registerLazySingleton(() => SaveN400Profile(sl()));
  sl.registerLazySingleton(() => UpdateN400Profile(sl()));
  sl.registerLazySingleton(() => CheckWizardCompletion(sl()));

  // 🆕 Questions Use Cases
  sl.registerLazySingleton(() => GetAllN400Questions(sl()));
  sl.registerLazySingleton(() => GetQuestionsByTheme(sl()));
  sl.registerLazySingleton(() => GetN400Themes(sl()));

  // 🆕 Personalization Use Case (el más importante)
  sl.registerLazySingleton(() => PersonalizeQuestions(
        profileRepository: sl(),
        questionsRepository: sl(),
        personalizationService: sl(),
      ));

  // ==================== REPOSITORIES ====================

  // AuthRepository - Maneja todas las operaciones de autenticación
  sl.registerLazySingleton<AuthRepository>(
  () => AuthRepositoryImpl(
    logger: sl<LoggerService>(),
    civicDataRepository: sl<CivicDataRepository>(), // 🆕 AGREGAR
  ),
);

  // CivicsRepository - Maneja las preguntas de civismo
  sl.registerLazySingleton<CivicsRepository>(
    () => CivicsRepositoryImpl(logger: sl()),
  );

  // QuizRepository - Maneja los quizzes
  sl.registerLazySingleton<QuizRepository>(
    () => QuizRepositoryImpl(logger: sl()),
  );

  // SrsRepository - Maneja el sistema de repetición espaciada
  sl.registerLazySingleton<SrsRepository>(
    () => SrsRepositoryImpl(
      firestore: sl(),
      srsService: sl(),
      logger: sl(),
    ),
  );

  // CivicDataRepository - Maneja datos de representantes locales
   sl.registerLazySingleton<CivicDataRepository>(
    () => CivicDataRepository(
      apiKey: dotenv.env['GOOGLE_CIVIC_API_KEY'] ?? '',
      logger: sl<LoggerService>(),
    ),
  );

  // 🆕 N400ProfileRepository - Maneja perfiles N-400 del usuario
  sl.registerLazySingleton<N400ProfileRepository>(
    () => N400ProfileRepositoryImpl(
      firestore: sl(),
      logger: sl(),
    ),
  );

  // 🆕 N400QuestionsRepository - Maneja preguntas N-400
  sl.registerLazySingleton<N400QuestionsRepository>(
    () => N400QuestionsRepositoryImpl(
      firestore: sl(),
      logger: sl(),
      cacheDuration: const Duration(hours: 24),
    ),
  );

  // ==================== SERVICES ====================

  // SrsService - Algoritmo de repetición espaciada
  sl.registerLazySingleton(() => SrsService());

  // 🆕 QuestionPersonalizationService - Motor de personalización
  sl.registerLazySingleton(() => QuestionPersonalizationService(
        logger: sl(),
      ));
}

/// Limpia todas las dependencias registradas
/// Útil para testing
void reset() {
  sl.reset();
}
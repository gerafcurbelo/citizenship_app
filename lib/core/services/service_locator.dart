// lib/core/services/service_locator.dart

import 'package:citizenship_app/core/services/hardcoded_officials_service.dart';
import 'package:citizenship_app/features/civics_lessons/data/repositories/political_officials_repository.dart';
import 'package:citizenship_app/features/civics_lessons/domain/services/question_enrichment_service.dart';
import 'package:citizenship_app/features/civics_lessons/domain/usecases/get_dynamic_question_data.dart';
import 'package:citizenship_app/features/quiz/domain/usecases/check_written_answer.dart';
import 'package:citizenship_app/features/reading/data/repositories/reading_repository_impl.dart';
import 'package:citizenship_app/features/reading/presentation/bloc/reading_practice_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
import 'package:citizenship_app/features/srs/domain/services/srs_service.dart';
import 'package:citizenship_app/features/srs/domain/repositories/srs_repository.dart';
import 'package:citizenship_app/features/srs/data/repositories/srs_repository_impl.dart';
import 'package:citizenship_app/core/services/logger_service.dart';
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

void init() {
  // ==================== PASO 1: FIREBASE INSTANCES ====================
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseAnalytics.instance);
  sl.registerLazySingleton(() => FirebaseCrashlytics.instance);

  // ==================== PASO 2: CORE SERVICES ====================
  
  sl.registerLazySingleton<LoggerService>(
    () => FirebaseLoggerService(
      analytics: sl<FirebaseAnalytics>(),
      crashlytics: sl<FirebaseCrashlytics>(),
      enableConsoleLogging: true,
    ),
  );

  // ✅ CAMBIO: Reemplazar WikidataService con HardcodedOfficialsService
sl.registerLazySingleton<HardcodedOfficialsService>(
  () => HardcodedOfficialsService(
    logger: sl<LoggerService>(),
  ),
);

  sl.registerLazySingleton(() => SrsService());

  sl.registerLazySingleton(() => QuestionPersonalizationService(
    logger: sl<LoggerService>(),
  ));

  // ==================== PASO 3: REPOSITORIES ====================

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      logger: sl<LoggerService>(),
    ),
  );

  sl.registerLazySingleton<CivicsRepository>(
    () => CivicsRepositoryImpl(logger: sl<LoggerService>()),
  );

  sl.registerLazySingleton<QuizRepository>(
    () => QuizRepositoryImpl(logger: sl<LoggerService>()),
  );

  sl.registerLazySingleton<SrsRepository>(
    () => SrsRepositoryImpl(
      firestore: sl<FirebaseFirestore>(),
      srsService: sl<SrsService>(),
      logger: sl<LoggerService>(),
    ),
  );

  sl.registerLazySingleton<PoliticalOfficialsRepository>(
  () => PoliticalOfficialsRepository(
    firestore: sl<FirebaseFirestore>(),
    hardcodedService: sl<HardcodedOfficialsService>(),
    logger: sl<LoggerService>(),
  ),
);

  sl.registerLazySingleton<N400ProfileRepository>(
    () => N400ProfileRepositoryImpl(
      firestore: sl<FirebaseFirestore>(),
      logger: sl<LoggerService>(),
    ),
  );

  sl.registerLazySingleton<N400QuestionsRepository>(
    () => N400QuestionsRepositoryImpl(
      firestore: sl<FirebaseFirestore>(),
      logger: sl<LoggerService>(),
      cacheDuration: const Duration(hours: 24),
    ),
  );

  sl.registerLazySingleton(() => ReadingRepository());

  // ==================== PASO 4: USE CASES ====================

  // Auth Use Cases
  sl.registerLazySingleton(() => GetUserStream(sl<AuthRepository>()));
  sl.registerLazySingleton(() => GetUserProfile(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignIn(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignUp(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignOut(sl<AuthRepository>()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl<AuthRepository>()));
  sl.registerLazySingleton(() => UpdateUserProgress(sl<AuthRepository>()));

  // Civics Use Cases
  sl.registerLazySingleton(() => GetCivicsQuestions(sl<CivicsRepository>()));
  
  sl.registerLazySingleton<GetDynamicQuestionData>(
    () => GetDynamicQuestionData(
      repository: sl<PoliticalOfficialsRepository>(),
      logger: sl<LoggerService>(),
    ),
  );

  // Quiz Use Cases
  sl.registerLazySingleton(() => CheckWrittenAnswer(sl<QuizRepository>()));

  // N-400 Use Cases
  sl.registerLazySingleton(() => GetN400Profile(sl<N400ProfileRepository>()));
  sl.registerLazySingleton(() => SaveN400Profile(sl<N400ProfileRepository>()));
  sl.registerLazySingleton(() => UpdateN400Profile(sl<N400ProfileRepository>()));
  sl.registerLazySingleton(() => CheckWizardCompletion(sl<N400ProfileRepository>()));
  sl.registerLazySingleton(() => GetAllN400Questions(sl<N400QuestionsRepository>()));
  sl.registerLazySingleton(() => GetQuestionsByTheme(sl<N400QuestionsRepository>()));
  sl.registerLazySingleton(() => GetN400Themes(sl<N400QuestionsRepository>()));
  
  sl.registerLazySingleton(() => PersonalizeQuestions(
    profileRepository: sl<N400ProfileRepository>(),
    questionsRepository: sl<N400QuestionsRepository>(),
    personalizationService: sl<QuestionPersonalizationService>(),
  ));

  // ==================== PASO 5: ENRICHMENT SERVICE ====================
  
  sl.registerLazySingleton<QuestionEnrichmentService>(
    () => QuestionEnrichmentService(
      getDynamicData: sl<GetDynamicQuestionData>(),
      logger: sl<LoggerService>(),
    ),
  );

  // ==================== PASO 6: BLOCS ====================

  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      getUserStream: sl<GetUserStream>(),
      signIn: sl<SignIn>(),
      signUp: sl<SignUp>(),
      signOut: sl<SignOut>(),
      getUserProfile: sl<GetUserProfile>(),
      signInWithGoogle: sl<SignInWithGoogle>(),
      logger: sl<LoggerService>(),
    ),
  );

  sl.registerFactory<CivicsBloc>(
    () => CivicsBloc(
      getCivicsQuestions: sl<GetCivicsQuestions>(),
      enrichmentService: sl<QuestionEnrichmentService>(),
      logger: sl<LoggerService>(),
    ),
  );

  sl.registerFactory<QuizCubit>(
    () => QuizCubit(
      srsRepository: sl<SrsRepository>(),
      authBloc: sl<AuthBloc>(),
      checkWrittenAnswer: sl<CheckWrittenAnswer>(),
      logger: sl<LoggerService>(),
    ),
  );

  sl.registerFactoryParam<FlashcardCubit, Map<String, dynamic>, void>(
    (params, _) => FlashcardCubit(
      updateUserProgress: sl<UpdateUserProgress>(),
      authBloc: sl<AuthBloc>(),
      logger: sl<LoggerService>(),
      topic: params['topic'],
      questions: params['questions'],
      initialProgress: params['initialProgress'],
    ),
  );

  sl.registerFactory<N400WizardBloc>(
    () => N400WizardBloc(
      saveProfile: sl<SaveN400Profile>(),
      getProfile: sl<GetN400Profile>(),
      updateProfile: sl<UpdateN400Profile>(),
      logger: sl<LoggerService>(),
    ),
  );

  sl.registerFactory<N400StudyBloc>(
    () => N400StudyBloc(
      personalizeQuestions: sl<PersonalizeQuestions>(),
      getThemes: sl<GetN400Themes>(),
      logger: sl<LoggerService>(),
    ),
  );

  sl.registerFactoryParam<N400InterviewCubit, List<PersonalizedQuestionEntity>, void>(
    (questions, _) => N400InterviewCubit(
      personalizationService: sl<QuestionPersonalizationService>(),
      logger: sl<LoggerService>(),
      questions: questions,
    ),
  );

  sl.registerFactory<ReadingPracticeCubit>(
    () => ReadingPracticeCubit(
      readingRepository: sl<ReadingRepository>(),
      quizRepository: sl<QuizRepository>(),
      srsRepository: sl<SrsRepository>(),
      authBloc: sl<AuthBloc>(),
      logger: sl<LoggerService>(),
    ),
  );
}

void reset() {
  sl.reset();
}
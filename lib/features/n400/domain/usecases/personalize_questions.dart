// lib/features/n400/domain/usecases/personalize_questions.dart

import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_profile_entity.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/entities/personalized_question_entity.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_profile_repository.dart';
import 'package:citizenship_app/features/n400/domain/repositories/n400_questions_repository.dart';
import 'package:citizenship_app/features/n400/domain/services/question_personalization_service.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class PersonalizeQuestions {
  final N400ProfileRepository profileRepository;
  final N400QuestionsRepository questionsRepository;
  final QuestionPersonalizationService personalizationService;

  PersonalizeQuestions({
    required this.profileRepository,
    required this.questionsRepository,
    required this.personalizationService,
  });

  /// Personaliza preguntas para un usuario
  /// 
  /// [userId] ID del usuario
  /// [theme] (Opcional) Filtrar por tema específico
  /// [difficulty] (Opcional) Filtrar por dificultad
  /// 
  /// Returns lista de preguntas personalizadas
  Future<Either<Failure, List<PersonalizedQuestionEntity>>> call({
    required String userId,
    String? theme,
    String? difficulty,
  }) async {
    // 1. Obtener perfil del usuario
    final profileResult = await profileRepository.getN400Profile(userId);

    return await profileResult.fold(
      (failure) => Left(failure),
      (profile) async {
        // 2. Obtener preguntas
        late Either<DataFailure, List<N400QuestionEntity>> questionsResult;

        if (theme != null) {
          questionsResult = await questionsRepository.getQuestionsByTheme(theme);
        } else if (difficulty != null) {
          questionsResult = await questionsRepository.getQuestionsByDifficulty(difficulty);
        } else {
          questionsResult = await questionsRepository.getAllQuestions();
        }

        return questionsResult.fold(
          (failure) => Left(failure),
          (questions) {
            // 3. Personalizar preguntas con el perfil del usuario
            final personalizedQuestions =
                personalizationService.personalizeQuestions(questions, profile);

            return Right(personalizedQuestions);
          },
        );
      },
    );
  }
}
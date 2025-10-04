/* lib/features/quiz/domain/usecases/save_quiz_result.dart
import 'package:citizenship_app/features/quiz/domain/repositories/quiz_repository.dart';

class SaveQuizResult {
  final QuizRepository repository;

  SaveQuizResult(this.repository);

  Future<void> call({
    required String userId,
    required int questionId,
    required bool wasCorrect,
  }) {
    return repository.saveQuizResult(
      userId: userId,
      questionId: questionId,
      wasCorrect: wasCorrect,
    );
  }
}
*/
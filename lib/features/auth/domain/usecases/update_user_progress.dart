// lib/features/auth/domain/usecases/update_user_progress.dart
import 'package:dartz/dartz.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/failures.dart';

class UpdateUserProgress {
  final AuthRepository repository;

  UpdateUserProgress(this.repository);

  Future<Either<AuthFailure, void>> call({
    required String userId,
    required String topic,
    required int newIndex,
    bool isCompleted = false,
  }) {
    return repository.updateUserProgress(
      userId: userId,
      topic: topic,
      newIndex: newIndex,
      isCompleted: isCompleted,
    );
  }
}
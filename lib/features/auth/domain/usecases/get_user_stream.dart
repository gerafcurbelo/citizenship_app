// lib/features/auth/domain/usecases/get_user_stream.dart

import 'package:firebase_auth/firebase_auth.dart' as auth; // 👈 4. Importar
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';

class GetUserStream {
  final AuthRepository repository;

  GetUserStream(this.repository);

  // 👇 5. Cambiar UserEntity? por auth.User?
  Stream<auth.User?> call() {
    return repository.user;
  }
}
// lib/features/auth/presentation/bloc/auth_event.dart

part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Evento para cuando el usuario intenta iniciar sesión
class SignInRequested extends AuthEvent {
  final String email;
  final String password;

  const SignInRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

/// Evento para cuando el usuario intenta registrarse
class SignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String firstName; // 🆕 NUEVO
  final String fullAddress; // 🆕 NUEVO

  const SignUpRequested({
    required this.email,
    required this.password,
    required this.firstName, // 🆕 NUEVO
    required this.fullAddress, // 🆕 NUEVO
  });

  @override
  List<Object?> get props => [email, password, firstName, fullAddress];
}

/// Evento para cuando el usuario cierra sesión
class SignOutRequested extends AuthEvent {}

/// Evento para iniciar sesión con Google
class GoogleSignInRequested extends AuthEvent {}

/// Evento para refrescar el perfil del usuario desde Firestore
class RefreshUserProfile extends AuthEvent {}
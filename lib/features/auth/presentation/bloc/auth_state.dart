// lib/features/auth/presentation/bloc/auth_state.dart

part of 'auth_bloc.dart'; // Lo crearemos en el paso 3

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

// Estado inicial, cuando la app recién arranca
class AuthInitial extends AuthState {}

// Estado de carga, mientras esperamos la respuesta de Firebase
class AuthLoading extends AuthState {}

// Estado cuando el usuario está autenticado
class Authenticated extends AuthState {
  final UserEntity user;

  const Authenticated(this.user);

  @override
  List<Object> get props => [user];
}

// Estado cuando el usuario no está autenticado
class Unauthenticated extends AuthState {}

// Estado para mostrar un mensaje de error
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object> get props => [message];
}
// lib/features/auth/presentation/bloc/auth_bloc.dart

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/auth/domain/entities/user_entity.dart';
import 'package:citizenship_app/features/auth/domain/usecases/get_user_profile.dart';
import 'package:citizenship_app/features/auth/domain/usecases/get_user_stream.dart';
import 'package:citizenship_app/features/auth/domain/usecases/sign_in.dart';
import 'package:citizenship_app/features/auth/domain/usecases/sign_out.dart';
import 'package:citizenship_app/features/auth/domain/usecases/sign_up.dart';
import 'package:citizenship_app/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GetUserStream _getUserStream;
  final GetUserProfile _getUserProfile;
  final SignIn _signIn;
  final SignUp _signUp;
  final SignOut _signOut;
  final SignInWithGoogle _signInWithGoogle;
  final LoggerService _logger;

  late final StreamSubscription<auth.User?> _userSubscription;

  AuthBloc({
    required GetUserStream getUserStream,
    required GetUserProfile getUserProfile,
    required SignIn signIn,
    required SignUp signUp,
    required SignOut signOut,
    required SignInWithGoogle signInWithGoogle,
    required LoggerService logger,
  })  : _getUserStream = getUserStream,
        _getUserProfile = getUserProfile,
        _signIn = signIn,
        _signUp = signUp,
        _signOut = signOut,
        _signInWithGoogle = signInWithGoogle,
        _logger = logger,
        super(AuthInitial()) {
    _logger.logInfo('AuthBloc created');

    // Escuchar cambios en el estado de autenticación de Firebase
    _userSubscription = _getUserStream().listen((firebaseUser) {
      _logger.logInfo('Firebase User changed', data: {
        'uid': firebaseUser?.uid ?? 'null',
        'email': firebaseUser?.email,
      });
      add(_AuthUserChanged(firebaseUser));
    });

    on<_AuthUserChanged>(_onAuthUserChanged);
    on<SignInRequested>(_onSignInRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<GoogleSignInRequested>(_onGoogleSignInRequested);
    on<RefreshUserProfile>(_onRefreshUserProfile);
  }

  Future<void> _onAuthUserChanged(
    _AuthUserChanged event,
    Emitter<AuthState> emit,
  ) async {
    final firebaseUser = event.firebaseUser;

    if (firebaseUser != null) {
      emit(AuthLoading());
      _logger.logInfo('Loading user profile', data: {'uid': firebaseUser.uid});

      final result = await _getUserProfile(firebaseUser.uid);

      result.fold(
        (failure) {
          _logger.logError(
            'Failed to load user profile',
            data: {
              'uid': firebaseUser.uid,
              'error': failure.message,
            },
          );
          emit(AuthError(failure.message));
          emit(Unauthenticated());
        },
        (userProfile) {
          _logger.logInfo('User profile loaded successfully', data: {
            'uid': userProfile.uid,
            'email': userProfile.email,
            'completedTopics': userProfile.completedTopics.length,
          });
          _logger.setUserId(userProfile.uid);
          _logger.setUserProperty('user_type', userProfile.userType);
          emit(Authenticated(userProfile));
        },
      );
    } else {
      _logger.logInfo('No user authenticated');
      _logger.setUserId(null);
      emit(Unauthenticated());
    }
  }

  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    _logger.logInfo('Sign in requested', data: {'email': event.email});

    final result = await _signIn(
      email: event.email,
      password: event.password,
    );

    result.fold(
      (failure) {
        _logger.logError(
          'Sign in failed',
          data: {
            'email': event.email,
            'error': failure.message,
            'code': failure.code,
          },
        );
        emit(AuthError(failure.message));
        // NO emitimos Unauthenticated aquí - el stream de Firebase lo manejará
      },
      (_) {
        _logger.logInfo('Sign in successful', data: {'email': event.email});
        // El estado Authenticated se emitirá cuando el stream de Firebase lo detecte
      },
    );
  }

  Future<void> _onSignUpRequested(
  SignUpRequested event,
  Emitter<AuthState> emit,
) async {
  emit(AuthLoading());
  _logger.logInfo('Sign up requested', data: {
    'email': event.email,
    'firstName': event.firstName, // 🆕 Agregar
  });

  final result = await _signUp(
    email: event.email,
    password: event.password,
    firstName: event.firstName, // 🆕 AGREGAR ESTA LÍNEA
    fullAddress: event.fullAddress, // 🆕 AGREGAR ESTA LÍNEA
  );

  result.fold(
    (failure) {
      _logger.logError(
        'Sign up failed',
        data: {
          'email': event.email,
          'error': failure.message,
          'code': failure.code,
        },
      );
      emit(AuthError(failure.message));
      emit(Unauthenticated());
    },
    (_) {
      _logger.logInfo('Sign up successful', data: {'email': event.email});
      // El estado Authenticated se emitirá cuando el stream de Firebase lo detecte
    },
  );
}

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    _logger.logInfo('Sign out requested');

    final result = await _signOut();

    result.fold(
      (failure) {
        _logger.logError('Sign out failed', data: {'error': failure.message});
        emit(AuthError(failure.message));
      },
      (_) {
        _logger.logInfo('Sign out successful');
        // El estado Unauthenticated se emitirá cuando el stream de Firebase lo detecte
      },
    );
  }

  Future<void> _onGoogleSignInRequested(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    _logger.logInfo('Google sign in requested');

    final result = await _signInWithGoogle();

    result.fold(
      (failure) {
        _logger.logError(
          'Google sign in failed',
          data: {
            'error': failure.message,
            'code': failure.code,
          },
        );
        emit(AuthError(failure.message));
        emit(Unauthenticated());
      },
      (_) {
        _logger.logInfo('Google sign in successful');
        // El estado Authenticated se emitirá cuando el stream de Firebase lo detecte
      },
    );
  }

  Future<void> _onRefreshUserProfile(
    RefreshUserProfile event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    _logger.logInfo('Refresh user profile requested');

    if (currentState is Authenticated) {
      final currentUid = currentState.user.uid;

      _logger.logInfo('Fetching updated profile', data: {'uid': currentUid});

      final result = await _getUserProfile(currentUid);

      result.fold(
        (failure) {
          _logger.logError(
            'Failed to refresh user profile',
            data: {
              'uid': currentUid,
              'error': failure.message,
            },
          );
          // Mantenemos el estado actual si falla el refresh
        },
        (updatedUserProfile) {
          _logger.logInfo('User profile refreshed successfully', data: {
            'uid': updatedUserProfile.uid,
            'completedTopics': updatedUserProfile.completedTopics.length,
          });
          emit(Authenticated(updatedUserProfile));
        },
      );
    } else {
      _logger.logWarning(
        'Cannot refresh profile - user not authenticated',
        data: {'currentState': currentState.runtimeType.toString()},
      );
    }
  }

  @override
  Future<void> close() {
    _logger.logInfo('AuthBloc closing');
    _userSubscription.cancel();
    return super.close();
  }
}

/// Evento interno para cambios en el estado de autenticación de Firebase
class _AuthUserChanged extends AuthEvent {
  final auth.User? firebaseUser;
  const _AuthUserChanged(this.firebaseUser);

  @override
  List<Object?> get props => [firebaseUser?.uid];
}
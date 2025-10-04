// lib/features/auth/data/repositories/auth_repository_impl.dart

import 'package:citizenship_app/features/civics_lessons/data/repositories/civic_data_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:citizenship_app/features/auth/data/models/user_model.dart';
import 'package:citizenship_app/features/auth/domain/entities/user_entity.dart';
import 'package:citizenship_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:citizenship_app/core/errors/exceptions.dart';
import 'package:citizenship_app/core/errors/failures.dart';
import 'package:citizenship_app/core/services/logger_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:dartz/dartz.dart';

class AuthRepositoryImpl implements AuthRepository {
  final auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  final LoggerService _logger;
  final CivicDataRepository _civicDataRepository; // 🆕 AGREGAR

  AuthRepositoryImpl({
    auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
    required LoggerService logger,
    required CivicDataRepository civicDataRepository, // 🆕 AGREGAR
  })  : _firebaseAuth = firebaseAuth ?? auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn(),
        _logger = logger,
        _civicDataRepository = civicDataRepository; // 🆕 AGREGAR

  @override
  Stream<auth.User?> get user {
    _logger.logInfo('Listening to auth state changes');
    return _firebaseAuth.authStateChanges();
  }

  @override
  Future<Either<AuthFailure, UserEntity>> getUserProfile(String uid) async {
    try {
      _logger.logInfo('Fetching user profile', data: {'uid': uid});

      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) {
        _logger.logWarning('User profile not found', data: {'uid': uid});
        return Left(AuthFailure(
          message: AuthException.profileNotFound().message,
          code: AuthException.profileNotFound().code,
        ));
      }

      final userProfile = UserModel.fromFirestore(doc);
      _logger.logInfo('User profile fetched successfully', data: {
        'uid': uid,
        'email': userProfile.email,
      });

      return Right(userProfile);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error fetching user profile',
        error: e,
        stackTrace: stackTrace,
        data: {'uid': uid, 'code': e.code},
      );
      return Left(AuthFailure(
        message: 'Error al cargar el perfil del usuario',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error fetching user profile',
        error: e,
        stackTrace: stackTrace,
        data: {'uid': uid},
      );
      return const Left(AuthFailure(
        message: 'Error inesperado al cargar el perfil',
      ));
    }
  }

  @override
  Future<Either<AuthFailure, void>> updateUserProgress({
    required String userId,
    required String topic,
    required int newIndex,
    bool isCompleted = false,
  }) async {
    try {
      _logger.logInfo('Updating user progress', data: {
        'userId': userId,
        'topic': topic,
        'newIndex': newIndex,
        'isCompleted': isCompleted,
      });

      final userDocRef = _firestore.collection('users').doc(userId);

      await _firestore.runTransaction((transaction) async {
        transaction.update(userDocRef, {
          'studyProgress.$topic': newIndex,
        });

        if (isCompleted) {
          transaction.update(userDocRef, {
            'completedTopics': FieldValue.arrayUnion([topic]),
          });
        }
      });

      _logger.logEvent('user_progress_updated', parameters: {
        'topic': topic,
        'index': newIndex,
        'completed': isCompleted,
      });

      return const Right(null);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error updating user progress',
        error: e,
        stackTrace: stackTrace,
        data: {
          'userId': userId,
          'topic': topic,
          'code': e.code,
        },
      );
      return Left(AuthFailure(
        message: 'Error al actualizar el progreso',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error updating user progress',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId, 'topic': topic},
      );
      return const Left(AuthFailure(
        message: 'Error inesperado al actualizar el progreso',
      ));
    }
  }

  @override
  Future<Either<AuthFailure, void>> signInWithGoogle() async {
    try {
      _logger.logInfo('Starting Google Sign-In');

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        _logger.logInfo('Google Sign-In cancelled by user');
        return Left(AuthFailure(
          message: AuthException.googleSignInCancelled().message,
          code: AuthException.googleSignInCancelled().code,
        ));
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final auth.AuthCredential credential = auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      // 🆕 VERIFICAR SI EL PERFIL EXISTE, SI NO, CREARLO
      final user = userCredential.user;
      if (user != null) {
        final userDoc = await _firestore.collection('users').doc(user.uid).get();
        
        if (!userDoc.exists) {
          // Crear perfil para nuevo usuario de Google
          await _firestore.collection('users').doc(user.uid).set({
            'email': user.email,
            'displayName': user.displayName ?? user.email?.split('@')[0],
            'userType': 'standard',
            'civicProgress': 0,
            'n400Progress': 0,
            'studyProgress': {},
            'completedTopics': [],
            'createdAt': FieldValue.serverTimestamp(),
          });
          _logger.logInfo('User profile created for Google sign-in', data: {'uid': user.uid});
        }
      }

      _logger.logInfo('Google Sign-In successful', data: {
        'uid': userCredential.user?.uid,
        'email': userCredential.user?.email,
      });

      _logger.logEvent('login', parameters: {
        'method': 'google',
      });

      return const Right(null);
    } on auth.FirebaseAuthException catch (e, stackTrace) {
      _logger.logError(
        'Firebase Auth error during Google Sign-In',
        error: e,
        stackTrace: stackTrace,
        data: {'code': e.code, 'message': e.message},
      );
      return Left(AuthFailure(
        message: _mapFirebaseAuthException(e).message,
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error during Google Sign-In',
        error: e,
        stackTrace: stackTrace,
      );
      return Left(AuthFailure(
        message: AuthException.googleSignInFailed().message,
        code: AuthException.googleSignInFailed().code,
      ));
    }
  }

  @override
  Future<Either<AuthFailure, void>> updateUserLocationData(
    String userId,
    String zipCode,
    Map<String, String> officials,
  ) async {
    try {
      _logger.logInfo('Updating user location data', data: {
        'userId': userId,
        'zipCode': zipCode,
        'officialsCount': officials.length,
      });

      await _firestore.collection('users').doc(userId).update({
        'zipCode': zipCode,
        'localOfficials': officials,
      });

      _logger.logEvent('user_location_updated', parameters: {
        'zipCode': zipCode,
      });

      return const Right(null);
    } on FirebaseException catch (e, stackTrace) {
      _logger.logError(
        'Firebase error updating location data',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId, 'code': e.code},
      );
      return Left(AuthFailure(
        message: 'Error al actualizar la ubicación',
        code: e.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error updating location data',
        error: e,
        stackTrace: stackTrace,
        data: {'userId': userId},
      );
      return const Left(AuthFailure(
        message: 'Error inesperado al actualizar la ubicación',
      ));
    }
  }

  @override
  Future<Either<AuthFailure, void>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _logger.logInfo('Attempting sign in', data: {'email': email});

      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _logger.logInfo('Sign in successful', data: {'email': email});
      _logger.logEvent('login', parameters: {'method': 'email'});

      return const Right(null);
    } on auth.FirebaseAuthException catch (e, stackTrace) {
      _logger.logError(
        'Firebase Auth error during sign in',
        error: e,
        stackTrace: stackTrace,
        data: {'email': email, 'code': e.code},
      );

      final exception = _mapFirebaseAuthException(e);
      return Left(AuthFailure(
        message: exception.message,
        code: exception.code,
      ));
    } catch (e, stackTrace) {
      _logger.logError(
        'Unexpected error during sign in',
        error: e,
        stackTrace: stackTrace,
        data: {'email': email},
      );
      return const Left(AuthFailure(
        message: 'Error inesperado al iniciar sesión',
      ));
    }
  }

  @override
Future<Either<AuthFailure, void>> signUp({
  required String email,
  required String password,
  required String firstName,
  required String fullAddress,
}) async {
  try {
    _logger.logInfo('Attempting sign up', data: {'email': email});

    final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = userCredential.user;
    if (user != null) {
      // Extraer zipCode de la dirección
      final zipCode = _extractZipCode(fullAddress);

      // Obtener representantes usando CivicDataRepository
      _logger.logInfo('Fetching representatives from Civic API');
      final representativesResult = await _civicDataRepository
          .getOfficialsByAddress(fullAddress);

      // Manejar el resultado (Either)
      final representatives = representativesResult.fold(
        (failure) {
          _logger.logWarning('Failed to fetch representatives', data: {
            'error': failure.message,
          });
          return <String, String>{}; // Map vacío si falla
        },
        (officials) => officials,
      );

      // Crear perfil con toda la información
      await _firestore.collection('users').doc(user.uid).set({
        'email': email,
        'displayName': firstName,
        'firstName': firstName,
        'fullAddress': fullAddress,
        'zipCode': zipCode,
        'userType': 'standard',
        'civicProgress': 0,
        'n400Progress': 0,
        'studyProgress': {},
        'completedTopics': [],
        'localOfficials': representatives,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _logger.logInfo('User profile created successfully', data: {
        'uid': user.uid,
        'firstName': firstName,
        'representativesCount': representatives.length,
      });
    }

    _logger.logInfo('Sign up successful', data: {'email': email});
    _logger.logEvent('sign_up', parameters: {'method': 'email'});

    return const Right(null);
  } on auth.FirebaseAuthException catch (e, stackTrace) {
    _logger.logError(
      'Firebase Auth error during sign up',
      error: e,
      stackTrace: stackTrace,
      data: {'email': email, 'code': e.code},
    );

    final exception = _mapFirebaseAuthException(e);
    return Left(AuthFailure(
      message: exception.message,
      code: exception.code,
    ));
  } catch (e, stackTrace) {
    _logger.logError(
      'Unexpected error during sign up',
      error: e,
      stackTrace: stackTrace,
      data: {'email': email},
    );
    return const Left(AuthFailure(
      message: 'Error inesperado al registrarse',
    ));
  }
}
  String _extractZipCode(String fullAddress) {
  final zipRegex = RegExp(r'\b\d{5}\b');
  final match = zipRegex.firstMatch(fullAddress);
  return match?.group(0) ?? '';
}

  @override
  Future<Either<AuthFailure, void>> signOut() async {
    try {
      _logger.logInfo('Signing out user');

      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);

      _logger.logInfo('Sign out successful');
      _logger.logEvent('logout');

      return const Right(null);
    } catch (e, stackTrace) {
      _logger.logError(
        'Error during sign out',
        error: e,
        stackTrace: stackTrace,
      );
      return const Left(AuthFailure(
        message: 'Error al cerrar sesión',
      ));
    }
  }

  /// Mapea excepciones de Firebase Auth a excepciones personalizadas
  AuthException _mapFirebaseAuthException(auth.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AuthException.userNotFound();
      case 'wrong-password':
        return AuthException.wrongPassword();
      case 'email-already-in-use':
        return AuthException.emailAlreadyInUse();
      case 'weak-password':
        return AuthException.weakPassword();
      case 'invalid-email':
        return AuthException.invalidEmail();
      case 'user-disabled':
        return AuthException.userDisabled();
      case 'operation-not-allowed':
        return AuthException.operationNotAllowed();
      case 'too-many-requests':
        return AuthException.tooManyRequests();
      default:
        return AuthException.unknown(details: e.message);
    }
  }
}
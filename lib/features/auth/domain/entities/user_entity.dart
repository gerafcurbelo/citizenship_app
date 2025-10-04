// lib/features/auth/domain/entities/user_entity.dart

import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String? email;
  final String? displayName;
  final String userType;
  final int civicProgress;
  final int n400Progress;
  final Map<String, int> studyProgress;
  final List<String> completedTopics;
  final String? zipCode; // 👇 1. AÑADE LA PROPIEDAD
  final Map<String, String> localOfficials; // 👇 1. AÑADE LA PROPIEDAD

  const UserEntity({
    required this.uid,
    this.email,
    this.displayName,
    required this.userType,
    required this.civicProgress,
    required this.n400Progress,
    required this.studyProgress,
    required this.completedTopics,
    this.zipCode, // 👇 2. AÑADE AL CONSTRUCTOR
    this.localOfficials = const {}, // 👇 2. AÑADE AL CONSTRUCTOR
  });

  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        userType,
        civicProgress,
        n400Progress,
        studyProgress,
        completedTopics,
        zipCode, // 👇 3. AÑADE A PROPS
        localOfficials, // 👇 3. AÑADE A PROPS
      ];
}
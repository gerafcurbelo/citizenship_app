// lib/features/auth/domain/entities/user_entity.dart
import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String? email;
  final String? displayName;
  final String? firstName; // 🆕
  final String userType;
  final int civicProgress;
  final int n400Progress;
  final Map<String, int> studyProgress;
  final List<String> completedTopics;
  final String? zipCode;
  final String? fullAddress; // 🆕 Dirección completa
  final String? stateCode;   // 🆕 Código de estado (FL, CA, NY, etc.)
  final Map<String, String> localOfficials;

  const UserEntity({
    required this.uid,
    this.email,
    this.displayName,
    this.firstName,
    required this.userType,
    required this.civicProgress,
    required this.n400Progress,
    required this.studyProgress,
    required this.completedTopics,
    this.zipCode,
    this.fullAddress,
    this.stateCode, // ✅ faltaba
    this.localOfficials = const {},
  });

  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        firstName,
        userType,
        civicProgress,
        n400Progress,
        studyProgress,
        completedTopics,
        zipCode,
        fullAddress,
        stateCode, // ✅ faltaba aquí también
        localOfficials,
      ];
}

// lib/features/auth/data/models/user_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:citizenship_app/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    super.email,
    super.displayName,
    required super.userType,
    required super.civicProgress,
    required super.n400Progress,
    required super.studyProgress,
    required super.completedTopics,
    super.zipCode, // 👇 AÑADE PARA PASARLO AL PADRE
    super.localOfficials, // 👇 AÑADE PARA PASARLO AL PADRE
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
  final data = doc.data() as Map<String, dynamic>;
  return UserModel(
    uid: doc.id,
    email: data['email'],
    displayName: data['displayName'],
    firstName: data['firstName'],
    userType: data['userType'] ?? 'standard',
    civicProgress: data['civicProgress'] ?? 0,
    n400Progress: data['n400Progress'] ?? 0,
    studyProgress: Map<String, int>.from(data['studyProgress'] ?? {}),
    completedTopics: List<String>.from(data['completedTopics'] ?? []),
    zipCode: data['zipCode'],
    fullAddress: data['fullAddress'],
    stateCode: data['stateCode'], // 🆕 AGREGAR
    localOfficials: Map<String, String>.from(data['localOfficials'] ?? {}),
  );
  }
}
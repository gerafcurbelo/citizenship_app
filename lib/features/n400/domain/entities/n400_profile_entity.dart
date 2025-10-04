// lib/features/n400/domain/entities/n400_profile_entity.dart

import 'package:equatable/equatable.dart';

class N400ProfileEntity extends Equatable {
  // Información Personal
  final String fullName;
  final String firstName;
  final String middleName;
  final String lastName;
  final DateTime dateOfBirth;
  final String countryOfBirth;
  final String currentAddress;
  
  // Elegibilidad
  final int age;
  final String yearsWithGreenCard; // "Menos de 3 años", "3-4 años", "5 o más años"
  final bool marriedToCitizen;
  
  // Estado Civil
  final String currentMaritalStatus;
  final bool hasPreviousMarriages;
  final int? marriageCount;
  
  // Hijos
  final bool hasChildren;
  final int? childrenCount;
  final bool? childrenLiveWithYou;
  
  // Direcciones
  final int addressCount;
  final bool livedOtherStates;
  
  // Empleo
  final bool currentlyEmployed;
  final int jobCount;
  final bool beenUnemployed;
  final bool selfEmployed;
  
  // Viajes
  final bool traveledOutsideUS;
  final int? tripCount;
  final bool? hadLongTrip;
  
  // Antecedentes
  final bool hasArrests;
  final bool hasTaxIssues;
  final bool owesChildSupport;
  final bool hasMilitaryService;
  final bool memberOfOrganizations;
  
  // Juramento
  final bool willingToTakeOath;
  final bool willingToServe;
  
  // Metadata
  final DateTime completedAt;
  final DateTime? lastUpdatedAt;

  const N400ProfileEntity({
    required this.fullName,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.dateOfBirth,
    required this.countryOfBirth,
    required this.currentAddress,
    required this.age,
    required this.yearsWithGreenCard,
    required this.marriedToCitizen,
    required this.currentMaritalStatus,
    required this.hasPreviousMarriages,
    this.marriageCount,
    required this.hasChildren,
    this.childrenCount,
    this.childrenLiveWithYou,
    required this.addressCount,
    required this.livedOtherStates,
    required this.currentlyEmployed,
    required this.jobCount,
    required this.beenUnemployed,
    required this.selfEmployed,
    required this.traveledOutsideUS,
    this.tripCount,
    this.hadLongTrip,
    required this.hasArrests,
    required this.hasTaxIssues,
    required this.owesChildSupport,
    required this.hasMilitaryService,
    required this.memberOfOrganizations,
    required this.willingToTakeOath,
    required this.willingToServe,
    required this.completedAt,
    this.lastUpdatedAt,
  });

  @override
  List<Object?> get props => [
        fullName,
        firstName,
        middleName,
        lastName,
        dateOfBirth,
        countryOfBirth,
        currentAddress,
        age,
        yearsWithGreenCard,
        marriedToCitizen,
        currentMaritalStatus,
        hasPreviousMarriages,
        marriageCount,
        hasChildren,
        childrenCount,
        childrenLiveWithYou,
        addressCount,
        livedOtherStates,
        currentlyEmployed,
        jobCount,
        beenUnemployed,
        selfEmployed,
        traveledOutsideUS,
        tripCount,
        hadLongTrip,
        hasArrests,
        hasTaxIssues,
        owesChildSupport,
        hasMilitaryService,
        memberOfOrganizations,
        willingToTakeOath,
        willingToServe,
        completedAt,
        lastUpdatedAt,
      ];

  /// Verifica si el usuario es elegible para aplicar
  bool get isEligible {
    // Regla básica: 18+ años y cumple requisito de green card
    if (age < 18) return false;
    
    if (yearsWithGreenCard == '5 o más años') return true;
    
    // Si tiene 3-4 años con green card, debe estar casado con ciudadano
    if (yearsWithGreenCard == '3-4 años' && marriedToCitizen) return true;
    
    return false;
  }

  /// Obtiene advertencias de elegibilidad
  List<String> get eligibilityWarnings {
    final warnings = <String>[];

    if (hadLongTrip == true) {
      warnings.add('Tuvo un viaje de más de 6 meses - puede afectar elegibilidad');
    }

    if (hasArrests) {
      warnings.add('Tiene arrestos - consulte con un abogado');
    }

    if (hasTaxIssues) {
      warnings.add('Tiene problemas de impuestos - resuelva antes de aplicar');
    }

    if (owesChildSupport) {
      warnings.add('Debe manutención de hijos - debe estar al día');
    }

    return warnings;
  }
}
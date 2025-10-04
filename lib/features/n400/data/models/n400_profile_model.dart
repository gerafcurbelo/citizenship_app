// lib/features/n400/data/models/n400_profile_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_profile_entity.dart';

class N400ProfileModel extends N400ProfileEntity {
  const N400ProfileModel({
    required super.fullName,
    required super.firstName,
    required super.middleName,
    required super.lastName,
    required super.dateOfBirth,
    required super.countryOfBirth,
    required super.currentAddress,
    required super.age,
    required super.yearsWithGreenCard,
    required super.marriedToCitizen,
    required super.currentMaritalStatus,
    required super.hasPreviousMarriages,
    super.marriageCount,
    required super.hasChildren,
    super.childrenCount,
    super.childrenLiveWithYou,
    required super.addressCount,
    required super.livedOtherStates,
    required super.currentlyEmployed,
    required super.jobCount,
    required super.beenUnemployed,
    required super.selfEmployed,
    required super.traveledOutsideUS,
    super.tripCount,
    super.hadLongTrip,
    required super.hasArrests,
    required super.hasTaxIssues,
    required super.owesChildSupport,
    required super.hasMilitaryService,
    required super.memberOfOrganizations,
    required super.willingToTakeOath,
    required super.willingToServe,
    required super.completedAt,
    super.lastUpdatedAt,
  });

  /// Convierte desde Firestore DocumentSnapshot
  factory N400ProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return N400ProfileModel(
      fullName: data['fullName'] ?? '',
      firstName: data['firstName'] ?? '',
      middleName: data['middleName'] ?? '',
      lastName: data['lastName'] ?? '',
      dateOfBirth: (data['dateOfBirth'] as Timestamp).toDate(),
      countryOfBirth: data['countryOfBirth'] ?? '',
      currentAddress: data['currentAddress'] ?? '',
      age: data['age'] ?? 0,
      yearsWithGreenCard: data['yearsWithGreenCard'] ?? '',
      marriedToCitizen: data['marriedToCitizen'] ?? false,
      currentMaritalStatus: data['currentMaritalStatus'] ?? '',
      hasPreviousMarriages: data['hasPreviousMarriages'] ?? false,
      marriageCount: data['marriageCount'],
      hasChildren: data['hasChildren'] ?? false,
      childrenCount: data['childrenCount'],
      childrenLiveWithYou: data['childrenLiveWithYou'],
      addressCount: data['addressCount'] ?? 0,
      livedOtherStates: data['livedOtherStates'] ?? false,
      currentlyEmployed: data['currentlyEmployed'] ?? false,
      jobCount: data['jobCount'] ?? 0,
      beenUnemployed: data['beenUnemployed'] ?? false,
      selfEmployed: data['selfEmployed'] ?? false,
      traveledOutsideUS: data['traveledOutsideUS'] ?? false,
      tripCount: data['tripCount'],
      hadLongTrip: data['hadLongTrip'],
      hasArrests: data['hasArrests'] ?? false,
      hasTaxIssues: data['hasTaxIssues'] ?? false,
      owesChildSupport: data['owesChildSupport'] ?? false,
      hasMilitaryService: data['hasMilitaryService'] ?? false,
      memberOfOrganizations: data['memberOfOrganizations'] ?? false,
      willingToTakeOath: data['willingToTakeOath'] ?? false,
      willingToServe: data['willingToServe'] ?? false,
      completedAt: (data['completedAt'] as Timestamp).toDate(),
      lastUpdatedAt: data['lastUpdatedAt'] != null 
          ? (data['lastUpdatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  /// Convierte desde las respuestas del wizard
  factory N400ProfileModel.fromWizardResponses(
    Map<String, dynamic> responses,
  ) {
    return N400ProfileModel(
      // Información personal (agregar al wizard si falta)
      fullName: responses['full_name'] ?? '',
      firstName: responses['first_name'] ?? '',
      middleName: responses['middle_name'] ?? '',
      lastName: responses['last_name'] ?? '',
      dateOfBirth: responses['date_of_birth'] ?? DateTime.now(),
      countryOfBirth: responses['country_of_birth'] ?? '',
      currentAddress: responses['current_address'] ?? '',
      
      // Elegibilidad
      age: responses['age'] ?? 0,
      yearsWithGreenCard: responses['years_with_gc'] ?? '',
      marriedToCitizen: responses['married_to_citizen'] ?? false,
      
      // Estado Civil
      currentMaritalStatus: responses['current_marital_status'] ?? '',
      hasPreviousMarriages: responses['previous_marriages'] ?? false,
      marriageCount: responses['marriage_count'],
      
      // Hijos
      hasChildren: responses['has_children'] ?? false,
      childrenCount: responses['children_count'],
      childrenLiveWithYou: responses['children_live_with_you'],
      
      // Direcciones
      addressCount: responses['address_count'] ?? 0,
      livedOtherStates: responses['lived_other_states'] ?? false,
      
      // Empleo
      currentlyEmployed: responses['currently_employed'] ?? false,
      jobCount: responses['job_count'] ?? 0,
      beenUnemployed: responses['been_unemployed'] ?? false,
      selfEmployed: responses['self_employed'] ?? false,
      
      // Viajes
      traveledOutsideUS: responses['traveled_outside_us'] ?? false,
      tripCount: responses['trip_count'],
      hadLongTrip: responses['long_trip'],
      
      // Antecedentes
      hasArrests: responses['arrests'] ?? false,
      hasTaxIssues: responses['tax_issues'] ?? false,
      owesChildSupport: responses['child_support'] ?? false,
      hasMilitaryService: responses['military_service'] ?? false,
      memberOfOrganizations: responses['organizations'] ?? false,
      
      // Juramento
      willingToTakeOath: responses['willing_to_take_oath'] ?? false,
      willingToServe: responses['willing_to_serve'] ?? false,
      
      completedAt: DateTime.now(),
    );
  }

  /// Convierte a Map para Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'fullName': fullName,
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'countryOfBirth': countryOfBirth,
      'currentAddress': currentAddress,
      'age': age,
      'yearsWithGreenCard': yearsWithGreenCard,
      'marriedToCitizen': marriedToCitizen,
      'currentMaritalStatus': currentMaritalStatus,
      'hasPreviousMarriages': hasPreviousMarriages,
      'marriageCount': marriageCount,
      'hasChildren': hasChildren,
      'childrenCount': childrenCount,
      'childrenLiveWithYou': childrenLiveWithYou,
      'addressCount': addressCount,
      'livedOtherStates': livedOtherStates,
      'currentlyEmployed': currentlyEmployed,
      'jobCount': jobCount,
      'beenUnemployed': beenUnemployed,
      'selfEmployed': selfEmployed,
      'traveledOutsideUS': traveledOutsideUS,
      'tripCount': tripCount,
      'hadLongTrip': hadLongTrip,
      'hasArrests': hasArrests,
      'hasTaxIssues': hasTaxIssues,
      'owesChildSupport': owesChildSupport,
      'hasMilitaryService': hasMilitaryService,
      'memberOfOrganizations': memberOfOrganizations,
      'willingToTakeOath': willingToTakeOath,
      'willingToServe': willingToServe,
      'completedAt': Timestamp.fromDate(completedAt),
      'lastUpdatedAt': lastUpdatedAt != null 
          ? Timestamp.fromDate(lastUpdatedAt!) 
          : null,
    };
  }
}
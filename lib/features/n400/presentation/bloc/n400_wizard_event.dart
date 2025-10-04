// lib/features/n400/presentation/bloc/n400_wizard_event.dart

part of 'n400_wizard_bloc.dart';

abstract class N400WizardEvent extends Equatable {
  const N400WizardEvent();

  @override
  List<Object?> get props => [];
}

/// Carga un perfil existente para editar
class LoadExistingProfile extends N400WizardEvent {
  final String userId;

  const LoadExistingProfile(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Envía el wizard completo (primera vez o retake completo)
class SubmitWizard extends N400WizardEvent {
  final String userId;
  final Map<String, dynamic> responses;
  final bool isRetake;

  const SubmitWizard({
    required this.userId,
    required this.responses,
    this.isRetake = false,
  });

  @override
  List<Object?> get props => [userId, responses, isRetake];
}

/// Actualiza solo algunos campos del perfil
class UpdateWizard extends N400WizardEvent {
  final String userId;
  final Map<String, dynamic> updates;

  const UpdateWizard({
    required this.userId,
    required this.updates,
  });

  @override
  List<Object?> get props => [userId, updates];
}
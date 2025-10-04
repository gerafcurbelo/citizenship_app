// lib/features/n400/presentation/bloc/n400_wizard_state.dart

part of 'n400_wizard_bloc.dart';

abstract class N400WizardState extends Equatable {
  const N400WizardState();

  @override
  List<Object?> get props => [];
}

class N400WizardInitial extends N400WizardState {}

class N400WizardLoading extends N400WizardState {}

class N400WizardLoaded extends N400WizardState {
  final N400ProfileEntity profile;

  const N400WizardLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

class N400WizardSaving extends N400WizardState {}

class N400WizardSuccess extends N400WizardState {}

class N400WizardError extends N400WizardState {
  final String message;

  const N400WizardError(this.message);

  @override
  List<Object?> get props => [message];
}
// lib/features/n400/presentation/bloc/n400_wizard_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:citizenship_app/features/n400/domain/usecases/save_n400_profile.dart';
import 'package:citizenship_app/features/n400/domain/usecases/get_n400_profile.dart';
import 'package:citizenship_app/features/n400/domain/usecases/update_n400_profile.dart';
import 'package:citizenship_app/features/n400/domain/entities/n400_profile_entity.dart';
import 'package:citizenship_app/core/services/logger_service.dart';

part 'n400_wizard_event.dart';
part 'n400_wizard_state.dart';

class N400WizardBloc extends Bloc<N400WizardEvent, N400WizardState> {
  final SaveN400Profile _saveProfile;
  final GetN400Profile _getProfile;
  final UpdateN400Profile _updateProfile;
  final LoggerService _logger;

  N400WizardBloc({
    required SaveN400Profile saveProfile,
    required GetN400Profile getProfile,
    required UpdateN400Profile updateProfile,
    required LoggerService logger,
  })  : _saveProfile = saveProfile,
        _getProfile = getProfile,
        _updateProfile = updateProfile,
        _logger = logger,
        super(N400WizardInitial()) {
    on<LoadExistingProfile>(_onLoadExistingProfile);
    on<SubmitWizard>(_onSubmitWizard);
    on<UpdateWizard>(_onUpdateWizard);
  }

  Future<void> _onLoadExistingProfile(
    LoadExistingProfile event,
    Emitter<N400WizardState> emit,
  ) async {
    emit(N400WizardLoading());
    _logger.logInfo('Loading existing N-400 profile', data: {
      'userId': event.userId,
    });

    final result = await _getProfile(event.userId);

    result.fold(
      (failure) {
        _logger.logWarning('No existing profile found', data: {
          'userId': event.userId,
          'error': failure.message,
        });
        emit(N400WizardInitial()); // No hay perfil, empezar de cero
      },
      (profile) {
        _logger.logInfo('Existing profile loaded', data: {
          'userId': event.userId,
          'completedAt': profile.completedAt.toIso8601String(),
        });
        emit(N400WizardLoaded(profile));
      },
    );
  }

  Future<void> _onSubmitWizard(
    SubmitWizard event,
    Emitter<N400WizardState> emit,
  ) async {
    emit(N400WizardSaving());
    _logger.logInfo('Submitting N-400 wizard', data: {
      'userId': event.userId,
      'isRetake': event.isRetake,
      'responseCount': event.responses.length,
    });

    final result = await _saveProfile(
      userId: event.userId,
      wizardResponses: event.responses,
    );

    result.fold(
      (failure) {
        _logger.logError('Failed to save N-400 profile', data: {
          'userId': event.userId,
          'error': failure.message,
        });
        emit(N400WizardError(failure.message));
      },
      (_) {
        _logger.logInfo('N-400 profile saved successfully', data: {
          'userId': event.userId,
        });

        _logger.logEvent('n400_wizard_completed', parameters: {
          'userId': event.userId,
          'isRetake': event.isRetake,
        });

        emit(N400WizardSuccess());
      },
    );
  }

  Future<void> _onUpdateWizard(
    UpdateWizard event,
    Emitter<N400WizardState> emit,
  ) async {
    emit(N400WizardSaving());
    _logger.logInfo('Updating N-400 profile', data: {
      'userId': event.userId,
      'fieldsToUpdate': event.updates.keys.toList(),
    });

    final result = await _updateProfile(
      userId: event.userId,
      updates: event.updates,
    );

    result.fold(
      (failure) {
        _logger.logError('Failed to update N-400 profile', data: {
          'userId': event.userId,
          'error': failure.message,
        });
        emit(N400WizardError(failure.message));
      },
      (_) {
        _logger.logInfo('N-400 profile updated successfully', data: {
          'userId': event.userId,
        });

        _logger.logEvent('n400_wizard_updated', parameters: {
          'userId': event.userId,
          'fieldsCount': event.updates.length,
        });

        emit(N400WizardSuccess());
      },
    );
  }
}
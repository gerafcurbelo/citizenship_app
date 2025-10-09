// lib/features/civics_lessons/presentation/bloc/civics_event.dart
part of 'civics_bloc.dart';

abstract class CivicsEvent extends Equatable {
  const CivicsEvent();

  @override
  List<Object?> get props => [];
}

/// Evento para cargar preguntas de civismo
class LoadCivicsQuestions extends CivicsEvent {
  final String? userStateCode;
  final String? language;

  const LoadCivicsQuestions({
    this.userStateCode,
    this.language = 'en',
  });

  @override
  List<Object?> get props => [userStateCode, language];
}

/// ✅ NUEVO: Evento para forzar recarga (limpia caché)
class RefreshCivicsQuestions extends CivicsEvent {
  final String? userStateCode;
  final String? language;

  const RefreshCivicsQuestions({
    this.userStateCode,
    this.language = 'en',
  });

  @override
  List<Object?> get props => [userStateCode, language];
}
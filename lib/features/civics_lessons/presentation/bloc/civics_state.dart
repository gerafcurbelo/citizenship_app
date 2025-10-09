// lib/features/civics_lessons/presentation/bloc/civics_state.dart
part of 'civics_bloc.dart';

abstract class CivicsState extends Equatable {
  const CivicsState();
  
  @override
  List<Object> get props => [];
}

/// Estado inicial
class CivicsInitial extends CivicsState {}

/// Estado de carga
class CivicsLoading extends CivicsState {}

/// Estado cuando las preguntas se cargaron exitosamente
class CivicsLoaded extends CivicsState {
  final List<QuestionEntity> questions;
  
  const CivicsLoaded(this.questions);
  
  @override
  List<Object> get props => [questions];
}

/// Estado de error
class CivicsError extends CivicsState {
  final String message;
  
  const CivicsError(this.message);
  
  @override
  List<Object> get props => [message];
}
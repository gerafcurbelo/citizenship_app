part of 'civics_bloc.dart';

abstract class CivicsState extends Equatable {
  const CivicsState();
  @override
  List<Object> get props => [];
}

class CivicsInitial extends CivicsState {}
class CivicsLoading extends CivicsState {}
class CivicsLoaded extends CivicsState {
  final List<QuestionEntity> questions;
  const CivicsLoaded(this.questions);
  @override
  List<Object> get props => [questions];
}
class CivicsError extends CivicsState {
  final String message;
  const CivicsError(this.message);
  @override
  List<Object> get props => [message];
}
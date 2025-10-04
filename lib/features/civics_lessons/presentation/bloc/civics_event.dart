part of 'civics_bloc.dart';

abstract class CivicsEvent extends Equatable {
  const CivicsEvent();
  @override
  List<Object> get props => [];
}

class LoadCivicsQuestions extends CivicsEvent {}
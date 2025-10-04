// lib/features/n400/presentation/bloc/n400_study_event.dart

part of 'n400_study_bloc.dart';

abstract class N400StudyEvent extends Equatable {
  const N400StudyEvent();

  @override
  List<Object?> get props => [];
}

class LoadPersonalizedQuestions extends N400StudyEvent {
  final String userId;
  final String? theme;
  final String? difficulty;

  const LoadPersonalizedQuestions({
    required this.userId,
    this.theme,
    this.difficulty,
  });

  @override
  List<Object?> get props => [userId, theme, difficulty];
}

class LoadThemes extends N400StudyEvent {}

class FilterByTheme extends N400StudyEvent {
  final String? theme; // null = mostrar todas

  const FilterByTheme(this.theme);

  @override
  List<Object?> get props => [theme];
}

class FilterByDifficulty extends N400StudyEvent {
  final String? difficulty; // null = mostrar todas

  const FilterByDifficulty(this.difficulty);

  @override
  List<Object?> get props => [difficulty];
}
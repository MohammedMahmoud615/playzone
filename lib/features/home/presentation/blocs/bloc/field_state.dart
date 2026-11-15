part of 'field_bloc.dart';

sealed class FieldState extends Equatable {
  const FieldState();

  @override
  List<Object> get props => [];
}

final class FieldInitial extends FieldState {}

final class FieldLoading extends FieldState {}

final class FieldLoaded extends FieldState {
  final List<FieldEntity> fields;

  const FieldLoaded({
    required this.fields,
  });

  @override
  List<Object> get props => [fields];
}

final class FieldIdLoaded extends FieldState {
  final FieldEntity fields;

  const FieldIdLoaded({
    required this.fields,
  });

  @override
  List<Object> get props => [fields];
}

final class FieldError extends FieldState {
  final String message;

  const FieldError({
    required this.message,
  });

  @override
  List<Object> get props => [message];
}
part of 'field_bloc.dart';

sealed class FieldEvent extends Equatable {
  const FieldEvent();

  @override
  List<Object> get props => [];
}

final class FieldGetAllEvent extends FieldEvent {
  const FieldGetAllEvent();
}

final class GetFieldByIdEvent extends FieldEvent {
  final int fieldId;

  const GetFieldByIdEvent({required this.fieldId});
    @override
  List<Object> get props => [fieldId];
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:playzone/features/home/domain/entities/field_entity.dart';
import 'package:playzone/features/home/domain/use_cases/get_all_field_use_case.dart';
import 'package:playzone/features/home/domain/use_cases/get_field_by_id_use_case.dart';

part 'field_event.dart';
part 'field_state.dart';

class FieldBloc extends Bloc<FieldEvent, FieldState> {
  final GetAllFieldUseCase getAllFields;
    final GetFieldByIdUseCase getFieldByIdUseCase;


  FieldBloc({required this.getAllFields, required this.getFieldByIdUseCase}) : super(FieldInitial()) {
    on<FieldGetAllEvent>(_fieldGetAllEvent);
    on<GetFieldByIdEvent>(_FieldByIdEvent);
  }
// ignore: non_constant_identifier_names
Future<void> _FieldByIdEvent(
  GetFieldByIdEvent event,
  Emitter<FieldState> emit,
) async {
  emit(FieldLoading());

  final result = await getFieldByIdUseCase(event.fieldId);

  result.fold(
    (failure) {
      emit(
        FieldError(
          message: failure.message,
        ),
      );
    },
    (field) {
      emit(
        FieldIdLoaded(
          fields: field,
        ),
      );
    },
  );
}
    Future<void> _fieldGetAllEvent(
      FieldGetAllEvent event,
      Emitter<FieldState> emit,
    ) async {
      emit(FieldLoading());

      final result = await getAllFields();

      result.fold(
        (failure) {
          emit(FieldError(message: failure.message));
        },
        (fields) {
          emit(FieldLoaded(fields: fields));
        },
      );
    }
  
}

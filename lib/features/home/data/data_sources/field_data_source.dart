import 'package:playzone/features/home/data/models/field_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class FieldDataSource {
  Future<List<FieldModel>> getAllField();
  Future<FieldModel> getFieldById(int id);
}

class FieldDataSourceImpl implements FieldDataSource {
  final SupabaseClient supabase;

  FieldDataSourceImpl({required this.supabase});

  @override
  Future<List<FieldModel>> getAllField() async {
    final result = await supabase.from('fields').select();
    return result.map((json) => FieldModel.fromJson(json)).toList();
  }

  @override
  Future<FieldModel> getFieldById(int id) async {
    final result = await supabase.from('fields').select().eq('id', id).single();
    return FieldModel.fromJson(result);
  }
}

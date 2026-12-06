import 'package:serena/models/task_category.dart';
import 'package:serena/services/supabase_client.dart';

/// CRUD `task_categories`.
class CategoryRepository {
  Future<List<TaskCategory>> fetchCategories(String userId) async {
    final rows = await Supa.client
        .from('task_categories')
        .select()
        .eq('user_id', userId)
        .order('name', ascending: true);
    return rows.map(TaskCategory.fromJson).toList();
  }

  Future<TaskCategory> createCategory({
    required String userId,
    required String name,
    String? color,
    String? icon,
  }) async {
    final row = await Supa.client
        .from('task_categories')
        .insert({
          'user_id': userId,
          'name': name.trim(),
          if (color != null) 'color': color,
          if (icon != null) 'icon': icon,
        })
        .select()
        .single();
    return TaskCategory.fromJson(row);
  }

  Future<void> deleteCategory(String id) async {
    await Supa.client.from('task_categories').delete().eq('id', id);
  }
}

import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:serena/models/task.dart';
import 'package:serena/services/supabase_client.dart';

/// CRUD `tasks` dengan penyimpanan lokal (GetStorage) & pending sync queue.
class TaskRepository {
  static const _localKeyPrefix = 'cached_tasks_';
  static const _pendingOpsPrefix = 'pending_task_ops_';

  List<Task> getLocalTasks(String userId) {
    try {
      final box = GetStorage();
      final list = box.read<List<dynamic>>('$_localKeyPrefix$userId');
      if (list != null) {
        return list
            .map((e) => Task.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  void saveLocalTasks(String userId, List<Task> tasks) {
    try {
      final box = GetStorage();
      box.write(
        '$_localKeyPrefix$userId',
        tasks.map((t) => t.toJson()).toList(),
      );
    } catch (_) {}
  }

  List<Map<String, dynamic>> _getPendingOps(String userId) {
    try {
      final list =
          GetStorage().read<List<dynamic>>('$_pendingOpsPrefix$userId');
      if (list != null) {
        return list
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _savePendingOps(
    String userId,
    List<Map<String, dynamic>> ops,
  ) async {
    try {
      await GetStorage().write('$_pendingOpsPrefix$userId', ops);
    } catch (_) {}
  }

  Future<void> _enqueueOp(String userId, Map<String, dynamic> op) async {
    final ops = _getPendingOps(userId);
    final taskId = op['task_id'] as String?;
    final type = op['op'] as String?;
    if (taskId != null && type == 'delete') {
      ops.removeWhere((e) => e['task_id'] == taskId);
      if (!taskId.startsWith('local_')) {
        ops.add(op);
      }
    } else if (taskId != null && type == 'update') {
      final existingCreateIdx = ops.indexWhere(
        (e) => e['task_id'] == taskId && e['op'] == 'create',
      );
      if (existingCreateIdx != -1) {
        ops[existingCreateIdx]['payload'] = op['payload'];
      } else {
        ops.removeWhere((e) => e['task_id'] == taskId && e['op'] == 'update');
        ops.add(op);
      }
    } else {
      ops.add(op);
    }
    await _savePendingOps(userId, ops);
  }

  Future<void> flushPendingOps(String userId) async {
    final ops = _getPendingOps(userId);
    if (ops.isEmpty) return;

    final remaining = <Map<String, dynamic>>[];
    final localToRemoteId = <String, String>{};

    for (var i = 0; i < ops.length; i++) {
      final op = ops[i];
      final type = op['op'] as String?;
      var taskId = op['task_id'] as String? ?? '';
      if (localToRemoteId.containsKey(taskId)) {
        taskId = localToRemoteId[taskId]!;
      }

      try {
        if (type == 'create') {
          final payload =
              Map<String, dynamic>.from(op['payload'] as Map)..remove('id');
          final row = await Supa.client
              .from('tasks')
              .insert(payload)
              .select()
              .single();
          final remote = Task.fromJson(row);
          if (taskId.startsWith('local_')) {
            localToRemoteId[taskId] = remote.id;
          }
        } else if (type == 'update') {
          if (taskId.startsWith('local_')) continue;
          final payload =
              Map<String, dynamic>.from(op['payload'] as Map)..remove('id');
          await Supa.client.from('tasks').update(payload).eq('id', taskId);
        } else if (type == 'delete') {
          if (taskId.startsWith('local_')) continue;
          await Supa.client.from('tasks').delete().eq('id', taskId);
        }
      } on Object catch (e) {
        debugPrint('flushPendingOps error on $type ($taskId): $e');
        remaining.addAll(ops.sublist(i));
        break;
      }
    }

    await _savePendingOps(userId, remaining);
  }

  Future<List<Task>> fetchTasks(String userId) async {
    try {
      await flushPendingOps(userId);
      final rows = await Supa.client
          .from('tasks')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      final remoteTasks = rows.map(Task.fromJson).toList();
      saveLocalTasks(userId, remoteTasks);
      return remoteTasks;
    } on Object {
      final local = getLocalTasks(userId);
      if (local.isNotEmpty) return local;
      rethrow;
    }
  }

  Future<Task> createTask(Task task) async {
    final localId = task.id.isNotEmpty
        ? task.id
        : 'local_${DateTime.now().microsecondsSinceEpoch}';
    final localTask = task.copyWith(id: localId);

    final currentLocal = getLocalTasks(task.userId);
    currentLocal.insert(0, localTask);
    saveLocalTasks(task.userId, currentLocal);

    try {
      final map = localTask.toJson()..remove('id');
      final row = await Supa.client
          .from('tasks')
          .insert(map)
          .select()
          .single();
      final createdRemote = Task.fromJson(row);

      final updatedLocal = getLocalTasks(task.userId);
      final idx = updatedLocal.indexWhere((t) => t.id == localId);
      if (idx != -1) {
        updatedLocal[idx] = createdRemote;
      } else {
        updatedLocal.insert(0, createdRemote);
      }
      saveLocalTasks(task.userId, updatedLocal);
      return createdRemote;
    } on Object {
      await _enqueueOp(task.userId, {
        'op': 'create',
        'task_id': localId,
        'payload': localTask.toJson(),
      });
      return localTask;
    }
  }

  Future<Task> updateTask(Task task) async {
    final currentLocal = getLocalTasks(task.userId);
    final idx = currentLocal.indexWhere((t) => t.id == task.id);
    if (idx != -1) {
      currentLocal[idx] = task;
      saveLocalTasks(task.userId, currentLocal);
    }

    if (task.id.startsWith('local_')) {
      await _enqueueOp(task.userId, {
        'op': 'update',
        'task_id': task.id,
        'payload': task.toJson(),
      });
      return task;
    }

    try {
      final map = task.toJson()..remove('id');
      final row = await Supa.client
          .from('tasks')
          .update(map)
          .eq('id', task.id)
          .select()
          .single();
      final updated = Task.fromJson(row);
      final list = getLocalTasks(task.userId);
      final i = list.indexWhere((t) => t.id == task.id);
      if (i != -1) {
        list[i] = updated;
        saveLocalTasks(task.userId, list);
      }
      return updated;
    } on Object {
      await _enqueueOp(task.userId, {
        'op': 'update',
        'task_id': task.id,
        'payload': task.toJson(),
      });
      return task;
    }
  }

  Future<void> deleteTask(String id, {String? userId}) async {
    if (userId != null) {
      final currentLocal = getLocalTasks(userId);
      currentLocal.removeWhere((t) => t.id == id);
      saveLocalTasks(userId, currentLocal);
    }

    if (id.startsWith('local_')) {
      if (userId != null) {
        await _enqueueOp(userId, {'op': 'delete', 'task_id': id});
      }
      return;
    }

    try {
      await Supa.client.from('tasks').delete().eq('id', id);
    } on Object {
      if (userId != null) {
        await _enqueueOp(userId, {'op': 'delete', 'task_id': id});
      }
    }
  }
}

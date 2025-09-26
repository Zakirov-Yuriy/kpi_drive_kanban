import 'dart:convert';
import 'package:collection/collection.dart';
import '../api/api_client.dart';
import '../../core/env.dart';
import '../../core/errors.dart';
import '../../core/logger.dart';
import '../../core/result.dart';
import '../../domain/models/task.dart';

abstract class ITaskRepository {
  Future<Result<List<Task>>> fetchTasks();
  Future<Result<void>> saveParentAndOrder({
    required int indicatorId,
    required int newParentId,
    required int newOrder,
  });
}

class TaskRepository implements ITaskRepository {
  final ApiClient _api;

  TaskRepository(this._api);

  @override
  Future<Result<List<Task>>> fetchTasks() async {
    try {
      final response = await _api.postForm(
        '/_api/indicators/get_mo_indicators',
        {
          'period_start': Env.periodStart,
          'period_end': Env.periodEnd,
          'period_key': Env.periodKey,
          'requested_mo_id': Env.requestedMoId,
          'behaviour_key': 'task,kpi_task',
          'with_result': 'false',
          'response_fields': 'name,indicator_to_mo_id,parent_id,order',
          'auth_user_id': Env.authUserId,
        },
      );

      final raw = response.data is String ? jsonDecode(response.data) : response.data;

    
      if (raw is Map) {
        logInfo('Top-level keys: ${raw.keys.take(8).toList()}');
      } else {
        logInfo('Top-level type: ${raw.runtimeType}');
      }

      final items = _findTaskList(raw);

      if (items.isEmpty) {
        logWarn('Не нашли список задач в ответе. Возвращаю пустой список.');
        return Result.ok(<Task>[]);
      }

      final tasks = items.map((e) => Task.fromJson(e)).toList();

      final unique = <int, Task>{for (final t in tasks) t.id: t}.values.toList();

      final byParent = groupBy<Task, int>(unique, (t) => t.parentId);
      final normalized = <Task>[];
      for (final entry in byParent.entries) {
        final sorted = [...entry.value]..sort((a, b) => a.order.compareTo(b.order));
        for (var i = 0; i < sorted.length; i++) {
          normalized.add(sorted[i].copyWith(order: i));
        }
      }

      return Result.ok(normalized);
    } on AppException catch (e) {
      return Result.err(e);
    } catch (e) {
      return Result.err(ApiException('Unexpected payload: $e'));
    }
  }

  
  List<Map<String, dynamic>> _findTaskList(dynamic node) {
    bool looksLikeTaskMap(Map m) {
      final keys = m.keys.map((e) => e.toString()).toSet();
      return keys.contains('indicator_to_mo_id') && keys.contains('name');
    }

    if (node is List) {
      final maps = node.whereType<Map>().cast<Map<String, dynamic>>().toList();
      if (maps.isNotEmpty && maps.any(looksLikeTaskMap)) {
        return maps;
      }
      for (final el in node) {
        final found = _findTaskList(el);
        if (found.isNotEmpty) return found;
      }
      return const [];
    }

    if (node is Map) {
      final commonKeys = ['data', 'items', 'list', 'rows', 'result', 'results', 'indicators'];
      for (final k in commonKeys) {
        if (node.containsKey(k)) {
          final found = _findTaskList(node[k]);
          if (found.isNotEmpty) return found;
        }
      }
      for (final v in node.values) {
        final found = _findTaskList(v);
        if (found.isNotEmpty) return found;
      }
      return const [];
    }

    return const [];
  }


  @override
  Future<Result<void>> saveParentAndOrder({
    required int indicatorId,
    required int newParentId,
    required int newOrder,
  }) async {
    try {
      await _api.postForm(
        '/_api/indicators/save_indicator_instance_field',
        {
          'period_start': Env.periodStart,
          'period_end': Env.periodEnd,
          'period_key': Env.periodKey,
          'indicator_to_mo_id': '$indicatorId',
          'field_name': 'parent_id',
          'field_value': '$newParentId',
          'auth_user_id': Env.authUserId,
        },
      );

      await _api.postForm(
        '/_api/indicators/save_indicator_instance_field',
        {
          'period_start': Env.periodStart,
          'period_end': Env.periodEnd,
          'period_key': Env.periodKey,
          'indicator_to_mo_id': '$indicatorId',
          'field_name': 'order',
          'field_value': '$newOrder',
          'auth_user_id': Env.authUserId,
        },
      );

      return Result.ok(null);
    } on AppException catch (e) {
      return Result.err(e);
    } catch (e) {
      return Result.err(ApiException('Unexpected error: $e'));
    }
  }
}

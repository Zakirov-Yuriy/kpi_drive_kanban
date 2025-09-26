import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/api/api_client.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/models/task.dart';
import '../../domain/services/board_service.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final taskRepositoryProvider = Provider<ITaskRepository>(
  (ref) => TaskRepository(ref.read(apiClientProvider)),
);
final boardServiceProvider = Provider<BoardService>((ref) => BoardService());

class BoardState {
  final bool loading;
  final List<Task> tasks;
  final Object? error;
  final bool syncing; 

  const BoardState({
    required this.loading,
    required this.tasks,
    this.error,
    this.syncing = false,
  });

  BoardState copyWith({
    bool? loading,
    List<Task>? tasks,
    Object? error = const _NoChange(),
    bool? syncing,
  }) => BoardState(
    loading: loading ?? this.loading,
    tasks: tasks ?? this.tasks,
    error: error is _NoChange ? this.error : error,
    syncing: syncing ?? this.syncing,
  );
}

class _NoChange {
  const _NoChange();
}

class BoardNotifier extends StateNotifier<BoardState> {
  final ITaskRepository _repo;
  final BoardService _service;

  BoardNotifier(this._repo, this._service)
    : super(const BoardState(loading: true, tasks: []));

  Future<void> load() async {
    state = state.copyWith(loading: true, error: null);
    final res = await _repo.fetchTasks();
    if (res.isOk) {
      state = state.copyWith(loading: false, tasks: res.data!);
    } else {
      state = state.copyWith(loading: false, error: res.error);
    }
  }

  List<BoardColumn> get columns => _service.buildColumns(state.tasks);

  Future<void> moveTask({
    required int taskId,
    required int fromParent,
    required int toParent,
    required int toIndex,
  }) async {
    if (state.syncing) return; 
    state = state.copyWith(syncing: true);

    final before = state.tasks;

    final tasks = [...state.tasks];
    final idx = tasks.indexWhere((t) => t.id == taskId);
    if (idx < 0) {
      state = state.copyWith(syncing: false);
      return;
    }
    final moving = tasks[idx];
    tasks.removeAt(idx);

    final destination = tasks.where((t) => t.parentId == toParent).toList();
    final clampedIndex = toIndex.clamp(0, destination.length);

    final left = <Task>[];
    final right = <Task>[];

    for (final t in tasks) {
      if (t.parentId == toParent)
        right.add(t);
      else
        left.add(t);
    }
    right.insert(clampedIndex, moving.copyWith(parentId: toParent));

    final updated = <Task>[];
    updated.addAll(left);
    updated.addAll(right);

    List<Task> reseq(List<Task> list, int pid) {
      final col = list.where((t) => t.parentId == pid).toList()
        ..sort((a, b) => a.order.compareTo(b.order));
      final out = <Task>[];
      for (var i = 0; i < col.length; i++) {
        out.add(col[i].copyWith(order: i));
      }
      return out;
    }

    final fromReseq = reseq(updated, fromParent);
    final toReseq = (fromParent == toParent)
        ? fromReseq
        : reseq(updated, toParent);

    List<Task> apply(List<Task> base, List<Task> patch, int pid) {
      final result = <Task>[];
      for (final t in base) {
        if (t.parentId == pid) {
          final newT = patch.firstWhere((p) => p.id == t.id, orElse: () => t);
          result.add(newT);
        } else {
          result.add(t);
        }
      }
      return result;
    }

    var optimistic = apply(updated, fromReseq, fromParent);
    optimistic = apply(optimistic, toReseq, toParent);

    state = state.copyWith(tasks: optimistic);

    final target = optimistic.firstWhere((t) => t.id == taskId);
    final save = await _repo.saveParentAndOrder(
      indicatorId: target.id,
      newParentId: target.parentId,
      newOrder: target.order,
    );

    if (!save.isOk) {
      state = state.copyWith(tasks: before);
    }

    state = state.copyWith(syncing: false);
  }
}

final boardNotifierProvider = StateNotifierProvider<BoardNotifier, BoardState>((
  ref,
) {
  return BoardNotifier(
    ref.read(taskRepositoryProvider),
    ref.read(boardServiceProvider),
  )..load();
});

enum BoardView { kanban, table }

final boardViewProvider = StateProvider<BoardView>((ref) => BoardView.kanban);

final selectedParentIdProvider = StateProvider<int?>((ref) {
  final columns = ref.watch(boardNotifierProvider.notifier).columns;
  return columns.isNotEmpty ? columns.first.parentId : null;
});

final selectedTaskIdProvider = StateProvider<int?>((ref) => null);
final draggingTaskIdProvider = StateProvider<int?>((ref) => null);


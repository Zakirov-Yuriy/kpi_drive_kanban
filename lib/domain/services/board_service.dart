import 'package:collection/collection.dart';
import '../models/task.dart';

class BoardColumn {
  final int parentId;
  final String title;
  final List<Task> tasks;

  BoardColumn({required this.parentId, required this.title, required this.tasks});

  BoardColumn copyWith({List<Task>? tasks}) =>
      BoardColumn(parentId: parentId, title: title, tasks: tasks ?? this.tasks);
}

class BoardService {
  List<BoardColumn> buildColumns(List<Task> tasks) {
    final groups = groupBy<Task, int>(tasks, (t) => t.parentId);
    final columns = groups.entries.map((e) {
      final sorted = [...e.value]..sort((a, b) => a.order.compareTo(b.order));
      return BoardColumn(
        parentId: e.key,
        title: 'Папка ${e.key}', 
        tasks: sorted,
      );
    }).toList();

    columns.sort((a, b) => a.parentId.compareTo(b.parentId));
    return columns;
  }

  List<Task> resequence(List<Task> tasks) {
    final out = <Task>[];
    for (var i = 0; i < tasks.length; i++) {
      out.add(tasks[i].copyWith(order: i));
    }
    return out;
  }
}

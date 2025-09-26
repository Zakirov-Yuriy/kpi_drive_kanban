import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/board_providers.dart';
import '../../domain/services/board_service.dart';
import '../../domain/models/task.dart';

class TableBoard extends ConsumerWidget {
  const TableBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(boardNotifierProvider.notifier);
    final columns = notifier.columns;
    final selectedPid = ref.watch(selectedParentIdProvider);
    final tasks = columns
        .firstWhere(
          (c) => c.parentId == selectedPid,
          orElse: () => columns.isNotEmpty
              ? columns.first
              : BoardColumn(parentId: 0, title: 'Пусто', tasks: []),
        )
        .tasks;

    return Row(
      children: [
        SizedBox(width: 260, child: _FoldersPane(columns: columns)),
        const VerticalDivider(width: 1),
        Expanded(flex: 2, child: _TasksTable(tasks: tasks)),
        const VerticalDivider(width: 1),
        const SizedBox(width: 320, child: _DetailsPane()),
      ],
    );
  }
}

class _FoldersPane extends ConsumerWidget {
  final List<BoardColumn> columns;
  const _FoldersPane({required this.columns});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPid = ref.watch(selectedParentIdProvider);

    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: columns.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        final c = columns[i];
        final selected = c.parentId == selectedPid;

        return DragTarget<int>(
          builder: (context, candidate, rejected) {
            final isHover = candidate.isNotEmpty;
            return ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: isHover
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.18)
                  : (selected
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.12)
                      : Theme.of(context).colorScheme.surface),
              leading: CircleAvatar(child: Text('${c.parentId % 10}')),
              title:
                  Text(c.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('PID: ${c.parentId}'),
              trailing: _Counter(c.tasks.length),
              onTap: () {
                ref.read(selectedParentIdProvider.notifier).state = c.parentId;
                ref.read(selectedTaskIdProvider.notifier).state = null;
              },
            );
          },
          onWillAccept: (taskId) => taskId != null,
          onAccept: (taskId) async {
            final allTasks = ref.read(boardNotifierProvider).tasks;
            final task = allTasks.firstWhere((t) => t.id == taskId);
            final notifier = ref.read(boardNotifierProvider.notifier);

            final freshColumns =
                ref.read(boardNotifierProvider.notifier).columns;
            final targetCol = freshColumns.firstWhere(
              (col) => col.parentId == c.parentId,
              orElse: () =>
                  BoardColumn(parentId: c.parentId, title: c.title, tasks: []),
            );
            final toIndex = targetCol.tasks.length;

            if (task.parentId == c.parentId) {
              ref.read(draggingTaskIdProvider.notifier).state = null;
              return;
            }

            await notifier.moveTask(
              taskId: task.id,
              fromParent: task.parentId,
              toParent: c.parentId,
              toIndex: toIndex,
            );

            ref.read(draggingTaskIdProvider.notifier).state = null;

            final err = ref.read(boardNotifierProvider).error;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(err != null
                    ? 'Ошибка сохранения. Откат'
                    : 'Перемещено в папку ${c.parentId}'),
              ),
            );
          },
        );
      },
    );
  }
}

class _Counter extends StatelessWidget {
  final int count;
  const _Counter(this.count);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.secondary.withOpacity(0.2),
      ),
      child: Text('$count'),
    );
  }
}

class _TasksTable extends ConsumerWidget {
  final List<Task> tasks;
  const _TasksTable({required this.tasks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(boardNotifierProvider.notifier);
    final selectedPid = ref.watch(selectedParentIdProvider) ?? 0;

    if (tasks.isEmpty) {
      return const Center(child: Text('Задач нет'));
    }

    return Column(
      children: [
        Container(
          height: 48,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'Задачи (${tasks.length})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            itemCount: tasks.length,
            onReorder: (oldIndex, newIndex) async {
              if (newIndex > oldIndex) newIndex -= 1;
              final t = tasks[oldIndex];
              await notifier.moveTask(
                taskId: t.id,
                fromParent: selectedPid,
                toParent: selectedPid,
                toIndex: newIndex,
              );
              final err = ref.read(boardNotifierProvider).error;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    err != null ? 'Ошибка сохранения. Откат' : 'Порядок обновлён',
                  ),
                ),
              );
            },
            proxyDecorator: (child, index, animation) {
              return Material(
                color:
                    Theme.of(context).colorScheme.surface.withOpacity(0.98),
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                child: child,
              );
            },
            itemBuilder: (context, index) {
              final t = tasks[index];

              return Container(
                key: ValueKey(t.id),
                margin: const EdgeInsets.symmetric(vertical: 6),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        Theme.of(context).dividerColor.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReorderableDragStartListener(
                      index: index,
                      child: const Padding(
                        padding: EdgeInsets.only(right: 8, top: 2),
                        child: Icon(Icons.drag_handle),
                      ),
                    ),

                    Draggable<int>(
                      data: t.id,
                      dragAnchorStrategy: pointerDragAnchorStrategy,
                      onDragStarted: () => ref
                          .read(draggingTaskIdProvider.notifier)
                          .state = t.id,
                      onDragEnd: (_) => ref
                          .read(draggingTaskIdProvider.notifier)
                          .state = null,
                      feedback: _TaskFeedbackChip(t.name),
                      feedbackOffset: const Offset(12, 12),
                      childWhenDragging: const Padding(
                        padding: EdgeInsets.only(right: 8, top: 2),
                        child: Opacity(
                          opacity: 0.4,
                          child: Icon(Icons.folder_open),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.only(right: 8, top: 2),
                        child: Icon(Icons.folder_open),
                      ),
                    ),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.name.isEmpty ? 'Без названия' : t.name,
                            softWrap: true,
                            overflow: TextOverflow.visible,
                            maxLines: null,
                            style:
                                Theme.of(context).textTheme.titleMedium,
                            textWidthBasis: TextWidthBasis.longestLine,
                          ),
                          const SizedBox(height: 6), 
                          Wrap(
                            spacing: 16,
                            runSpacing: 6,
                            children: [
                              _kv('ID', '${t.id}'),
                              _kv('PID', '${t.parentId}'),
                              _kv('Позиция', '${t.order}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _kv(String k, String v) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$k: ', style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(v),
      ],
    );
  }
}

class _TaskFeedbackChip extends StatelessWidget {
  final String name;
  const _TaskFeedbackChip(this.name);

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          name.isEmpty ? 'Без названия' : name,
          softWrap: true,
          overflow: TextOverflow.visible,
          maxLines: null,
        ),
      ),
    );
  }
}

class _DetailsPane extends ConsumerWidget {
  const _DetailsPane();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(boardNotifierProvider).tasks;
    final taskId = ref.watch(selectedTaskIdProvider);
    final task = tasks.firstWhere(
      (t) => t.id == taskId,
      orElse: () => Task(id: 0, parentId: 0, name: '', order: 0),
    );

    if (taskId == null || task.id == 0) {
      return const Center(child: Text('Выберите задачу'));
    }

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Детали', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          _kv('Название', task.name.isEmpty ? 'Без названия' : task.name),
          _kv('ID', '${task.id}'),
          _kv('PID (папка)', '${task.parentId}'),
          _kv('Порядок', '${task.order}'),
          const Divider(height: 24),
          Text('Комментарии',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Нет комментариев. (Точка расширения: сюда можно подтягивать историю/комменты, когда бэкенд их даст.)',
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(k,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(v)),
        ],
      ),
    );
  }
}

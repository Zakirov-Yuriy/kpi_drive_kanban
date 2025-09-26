import 'package:drag_and_drop_lists/drag_and_drop_lists.dart';
import 'package:drag_and_drop_lists/drag_handle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/board_providers.dart';

import 'kanban_column.dart';
import 'task_card.dart';

class KanbanBoard extends ConsumerWidget {
  const KanbanBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(boardNotifierProvider);
    final notifier = ref.read(boardNotifierProvider.notifier);

    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 8),
            const Text('Не удалось загрузить задачи'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => notifier.load(),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    final columns = notifier.columns;

    final dndLists = columns.map((c) {
      return DragAndDropList(
        header: KanbanColumnHeader(column: c),
        canDrag: false, 
        children: c.tasks.map<DragAndDropItem>((t) {
          return DragAndDropItem(
            canDrag: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 8, right: 8, top: 6),
                  child: DragHandle(
                    child: Icon(Icons.drag_indicator),
                  ),
                ),
                Expanded(child: TaskCard(task: t)),
              ],
            ),
          );
        }).toList(),
      );
    }).toList();

    return AbsorbPointer(
      absorbing: state.syncing,
      child: Stack(
        children: [
          DragAndDropLists(
            children: dndLists,
            itemDragOnLongPress:
                false, 
            listDragOnLongPress:
                false, 

            onItemReorder:
                (oldItemIndex, oldListIndex, newItemIndex, newListIndex) {
                  final fromColumn = columns[oldListIndex];
                  final toColumn = columns[newListIndex];
                  final movedTask = fromColumn.tasks[oldItemIndex];

                  notifier
                      .moveTask(
                        taskId: movedTask.id,
                        fromParent: fromColumn.parentId,
                        toParent: toColumn.parentId,
                        toIndex: newItemIndex,
                      )
                      .then((_) {
                        if (ref.read(boardNotifierProvider).error != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Ошибка сохранения. Откат изменений',
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Изменения сохранены'),
                            ),
                          );
                        }
                      });
                },
            onListReorder: (oldListIndex, newListIndex) {
            },
            listPadding: const EdgeInsets.all(8),
            itemDecorationWhileDragging: BoxDecoration(
              color: Theme.of(context).cardColor, 
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.20),
                width: 1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000), 
                  blurRadius: 14,
                  spreadRadius: 1,
                  offset: Offset(0, 8),
                ),
              ],
            ),

            listDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.all(Radius.circular(16)),
            ),
            axis: Axis.horizontal,
            listWidth: 320,
          ),
          if (state.syncing)
            const Positioned(left: 16, bottom: 16, child: _SavingChip()),
        ],
      ),
    );
  }
}

class _SavingChip extends StatelessWidget {
  const _SavingChip();

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      label: const Text('Сохранение...'),
    );
  }
}

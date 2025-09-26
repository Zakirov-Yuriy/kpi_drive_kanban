import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/kanban_board.dart';
import '../widgets/table_board.dart';
import '../providers/board_providers.dart';

class KanbanScreen extends ConsumerWidget {
  const KanbanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(boardViewProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KPI-Drive — Канбан'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SegmentedButton<BoardView>(
              segments: const [
                ButtonSegment(value: BoardView.kanban, label: Text('Канбан'), icon: Icon(Icons.view_kanban)),
                ButtonSegment(value: BoardView.table, label: Text('Таблицы'), icon: Icon(Icons.table_chart)),
              ],
              selected: {view},
              onSelectionChanged: (s) => ref.read(boardViewProvider.notifier).state = s.first,
            ),
          ),
        ],
      ),
      body: const SafeArea(
        child: _Body(),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(boardNotifierProvider);
    final view = ref.watch(boardViewProvider);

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
              onPressed: () => ref.read(boardNotifierProvider.notifier).load(),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    return switch (view) {
      BoardView.kanban => const KanbanBoard(),
      BoardView.table => const TableBoard(),
    };
  }
}

import 'package:flutter/material.dart';
import '../../domain/services/board_service.dart';

class KanbanColumnHeader extends StatelessWidget {
  final BoardColumn column;
  const KanbanColumnHeader({super.key, required this.column});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          Text(column.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 12,
            child: Text('${column.tasks.length}'),
          ),
        ],
      ),
    );
  }
}

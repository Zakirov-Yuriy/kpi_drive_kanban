import 'package:flutter/material.dart';
import '../../domain/models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
  clipBehavior: Clip.antiAlias,
  child: Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(task.name.isEmpty ? 'Без названия' : task.name,
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.tag, size: 16),
            const SizedBox(width: 4),
            Text('ID: ${task.id}'),
            const SizedBox(width: 12),
            const Icon(Icons.folder, size: 16),
            const SizedBox(width: 4),
            Text('PID: ${task.parentId}'),
          ],
        ),
      ],
    ),
  ),
);


  }
}

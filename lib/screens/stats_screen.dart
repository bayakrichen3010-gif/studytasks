import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/stat_card.dart';

class StatsScreen extends StatelessWidget {
  final List<Task> tasks;
  const StatsScreen({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final done = tasks.where((t) => t.done).length;
    final todo = total - done;
    final high = tasks.where((t) => t.priority == Priority.haute).length;
    final progress = total == 0 ? 0.0 : done / total;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.8,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  StatCard(icon: Icons.list, value: '$total', label: 'Total', color: Colors.indigo),
                  StatCard(icon: Icons.check_circle, value: '$done', label: 'Terminées', color: Colors.green),
                  StatCard(icon: Icons.pending_actions, value: '$todo', label: 'À faire', color: Colors.orange),
                  StatCard(icon: Icons.priority_high, value: '$high', label: 'Haute priorité', color: Colors.red),
                ],
              ),
            ),
            Text('Progression : ${(progress * 100).round()} %',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, minHeight: 10),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

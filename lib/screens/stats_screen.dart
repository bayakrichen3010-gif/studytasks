import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/stat_card.dart';

class StatsScreen extends StatelessWidget {
  final List<Task> tasks;
  const StatsScreen({super.key, required this.tasks});

  static const _animation = Duration(milliseconds: 800);

  // Barre animée de 0 jusqu'à la valeur
  Widget _animatedBar(double value, Color? color, Color? background, double height) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: _animation,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => LinearProgressIndicator(
        value: v,
        minHeight: height,
        color: color,
        backgroundColor: background,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }

  Widget _priorityRow(String label, int count, int total, Color color) {
    final value = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label)),
          Expanded(
            child: _animatedBar(value, color, color.withValues(alpha: 0.15), 10),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 24,
            child: Text(
              '$count',
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insights, size: 96, color: colors.primary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text('Pas encore de statistiques', style: text.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Ajoute ta première tâche pour suivre ta progression.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final total = tasks.length;
    final done = tasks.where((t) => t.done).length;
    final todo = total - done;
    final high = tasks.where((t) => t.priority == Priority.haute).length;
    final medium = tasks.where((t) => t.priority == Priority.moyenne).length;
    final low = tasks.where((t) => t.priority == Priority.basse).length;
    final progress = total == 0 ? 0.0 : done / total;
    final allDone = total > 0 && done == total;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: total == 0
          ? _emptyState(context)
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Message « Bravo ! » quand tout est terminé
                    if (allDone)
                      Card(
                        color: Colors.green.withValues(alpha: 0.15),
                        child: const ListTile(
                          leading: Icon(Icons.celebration, color: Colors.green, size: 32),
                          title: Text('Bravo !'),
                          subtitle: Text('Toutes tes tâches sont terminées.'),
                        ),
                      ),
                    // Carte de progression
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('Progression', style: text.titleMedium),
                                const Spacer(),
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: progress),
                                  duration: _animation,
                                  builder: (context, v, _) => Text(
                                    '${(v * 100).round()} %',
                                    style: text.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _animatedBar(progress, null, null, 12),
                            const SizedBox(height: 8),
                            Text(
                              '$done sur $total tâches terminées',
                              style: text.bodyMedium
                                  ?.copyWith(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Les 4 cartes de statistiques
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 2.2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        StatCard(icon: Icons.list_alt, value: total, label: 'Total', color: Colors.indigo),
                        StatCard(icon: Icons.check_circle, value: done, label: 'Terminées', color: Colors.green),
                        StatCard(icon: Icons.pending_actions, value: todo, label: 'À faire', color: Colors.orange),
                        StatCard(icon: Icons.priority_high, value: high, label: 'Haute priorité', color: Colors.red),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Répartition par priorité
                    Text('Répartition par priorité', style: text.titleMedium),
                    const SizedBox(height: 12),
                    _priorityRow('Haute', high, total, Colors.red),
                    _priorityRow('Moyenne', medium, total, Colors.orange),
                    _priorityRow('Basse', low, total, Colors.green),
                  ],
                ),
              ),
            ),
    );
  }
}

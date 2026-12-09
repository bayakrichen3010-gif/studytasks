import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/task.dart';
import 'focus_screen.dart';

class DetailScreen extends StatelessWidget {
  final Task task;
  const DetailScreen({super.key, required this.task});

  Color get _priorityColor => switch (task.priority) {
        Priority.haute => Colors.red,
        Priority.moyenne => Colors.orange,
        Priority.basse => Colors.green,
      };

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openLink(BuildContext context) async {
    if (task.link.isEmpty) {
      _showMessage(context, 'Cette tâche n\'a pas de lien');
      return;
    }
    final uri = Uri.tryParse(task.link);
    if (uri == null || !await launchUrl(uri)) {
      if (context.mounted) {
        _showMessage(context, 'Impossible d\'ouvrir le lien');
      }
    }
  }

  Future<void> _share(BuildContext context) async {
    final text = task.description.isEmpty
        ? task.title
        : '${task.title}\n${task.description}';
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: task.title),
      );
    } catch (_) {
      if (context.mounted) {
        _showMessage(context, 'Le partage n\'est pas disponible ici');
      }
    }
  }

  Future<void> _copyDescription(BuildContext context) async {
    if (task.description.isEmpty) {
      _showMessage(context, 'Aucune description à copier');
      return;
    }
    await Clipboard.setData(ClipboardData(text: task.description));
    if (context.mounted) {
      _showMessage(context, 'Copié');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = _priorityColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la tâche'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Partager',
            onPressed: () => _share(context),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // En-tête : logo, titre, priorité et statut
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 120,
                      color: color.withValues(alpha: 0.15),
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/logo.png',
                        height: 64,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.task_alt, size: 56, color: color),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: text.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                avatar: Icon(Icons.flag, color: color, size: 18),
                                label: Text('Priorité : ${task.priority.name}'),
                              ),
                              Chip(
                                avatar: Icon(
                                  task.done
                                      ? Icons.check_circle
                                      : Icons.schedule,
                                  size: 18,
                                  color: task.done ? Colors.green : colors.primary,
                                ),
                                label: Text(task.done
                                    ? 'Statut : terminée'
                                    : 'Statut : à faire'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Description : appui long pour copier
              GestureDetector(
                onLongPress: () => _copyDescription(context),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Description', style: text.titleMedium),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.copy, size: 20),
                              tooltip: 'Copier',
                              onPressed: () => _copyDescription(context),
                            ),
                          ],
                        ),
                        Text(
                          task.description.isEmpty
                              ? 'Aucune description'
                              : task.description,
                          style: text.bodyLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Appui long sur la description pour la copier',
                          style: text.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Actions
              FilledButton.icon(
                onPressed: () => _openLink(context),
                icon: const Icon(Icons.open_in_browser),
                label: const Text('Ouvrir le lien'),
              ),
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => FocusScreen(task: task)),
                ),
                icon: const Icon(Icons.timer),
                label: const Text('Mode Focus'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _share(context),
                icon: const Icon(Icons.share),
                label: const Text('Partager'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

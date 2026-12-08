
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/task.dart';

class DetailScreen extends StatelessWidget {
  final Task task;
  const DetailScreen({super.key, required this.task});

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
    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Partager',
            onPressed: () => _share(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Center(
            child: Stack(
              alignment: Alignment.bottomLeft,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  height: 60,
                  width: 60,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported);
                  },
                ),
                Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  color: Colors.black54,
                  child: Text(
                    'Priorité : ${task.priority.name}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
<<<<<<< HEAD
                GestureDetector(
                  onLongPress: () => _copyDescription(context),
                  child: Text(task.description.isEmpty
                      ? 'Aucune description'
                      : task.description),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Appui long sur la description pour la copier',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
=======
                Text(
                  task.description.isEmpty
                      ? 'Aucune description'
                      : task.description,
>>>>>>> 4697d73ab6dd03a9f3d7d828e210c5dc3655834d
                ),
                const SizedBox(height: 8),
                Text(
                  task.done
                      ? 'Statut : terminée'
                      : 'Statut : à faire',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _openLink(context),
                      icon: const Icon(Icons.open_in_browser),
                      label: const Text('Ouvrir le lien'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () => _share(context),
                      icon: const Icon(Icons.share),
                      label: const Text('Partager'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

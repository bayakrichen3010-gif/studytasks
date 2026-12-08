
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/task.dart';

class DetailScreen extends StatelessWidget {
  final Task task;
  const DetailScreen({super.key, required this.task});

  Future<void> _openLink(BuildContext context) async {
    final uri = Uri.tryParse(task.link);
    if (uri == null || !await launchUrl(uri)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir le lien')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(task.title)),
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
                Text(
                  task.description.isEmpty
                      ? 'Aucune description'
                      : task.description,
                ),
                const SizedBox(height: 8),
                Text(
                  task.done
                      ? 'Statut : terminée'
                      : 'Statut : à faire',
                ),
                const SizedBox(height: 16),
                if (task.link.isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: () => _openLink(context),
                    icon: const Icon(Icons.open_in_browser),
                    label: const Text('Ouvrir le lien'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manga App')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Welcome back', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Your manga reading space.', style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          const _PhaseCard(icon: Icons.auto_stories_outlined, title: 'Continue reading', description: 'Your reading history and progress will appear here after catalogue and reader integration.'),
          const SizedBox(height: 12),
          const _PhaseCard(icon: Icons.new_releases_outlined, title: 'Latest updates', description: 'Chapter update checking will be connected in a later phase.'),
          const SizedBox(height: 12),
          const _PhaseCard(icon: Icons.recommend_outlined, title: 'Recommendations', description: 'Personalised recommendations will be added after source integration.'),
        ],
      ),
    );
  }
}

class _PhaseCard extends StatelessWidget {
  const _PhaseCard({required this.icon, required this.title, required this.description});
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 5),
          Text(description, style: Theme.of(context).textTheme.bodyMedium),
        ])),
      ]),
    ),
  );
}

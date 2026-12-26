import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            tooltip: 'Manga sources',
            onPressed: () => context.push('/sources'),
            icon: const Icon(Icons.extension_outlined),
          ),
        ],
      ),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      TextField(
        enabled: false,
        decoration: InputDecoration(
          hintText: 'Search manga (coming in Phase 2)',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      const SizedBox(height: 20),
      const _InfoTile(icon: Icons.public, title: 'Online sources', text: 'The parser adapter and source catalogue will be integrated after the parser audit.'),
      const _InfoTile(icon: Icons.filter_alt_outlined, title: 'Search and filters', text: 'Search by title, author, genre and source will be implemented with the catalogue.'),
      const _InfoTile(icon: Icons.swap_horiz, title: 'Alternative sources', text: 'Finding equivalent titles across sources is planned for a later phase.'),
    ]),
  );
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title;
  final String text;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 8),
    leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
    title: Text(title),
    subtitle: Text(text),
  );
}

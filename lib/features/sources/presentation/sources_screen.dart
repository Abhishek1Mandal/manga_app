import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/source_providers.dart';
import '../domain/parser_contracts.dart';

class SourcesScreen extends ConsumerWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final capabilities = ref.watch(parserCapabilitiesProvider);
    final sources = ref.watch(mangaSourcesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manga Sources'),
        actions: [
          IconButton(
            tooltip: 'Refresh source catalogue',
            onPressed: () {
              ref.invalidate(parserCapabilitiesProvider);
              ref.invalidate(mangaSourcesProvider);
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(parserCapabilitiesProvider);
          ref.invalidate(mangaSourcesProvider);
          await ref.read(mangaSourcesProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            capabilities.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => _StatusCard(
                icon: Icons.error_outline,
                title: 'Parser status unavailable',
                message: error.toString(),
                warning: true,
              ),
              data: (value) => _StatusCard(
                icon: value.integrated ? Icons.extension : Icons.extension_off,
                title: value.integrated
                    ? '${value.sourceCount} parser sources loaded'
                    : 'Parser engine unavailable',
                message: value.message ?? 'Parser runtime status is unknown.',
                warning: !value.integrated,
                detail: value.integrated
                    ? 'Revision ${value.parserRevision ?? "unknown"} • API ${value.parserApiVersion ?? "?"}'
                    : null,
              ),
            ),
            const SizedBox(height: 14),
            sources.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => _StatusCard(
                icon: Icons.cloud_off,
                title: 'Unable to load parser sources',
                message: error.toString(),
                warning: true,
              ),
              data: (items) => _SourceList(items: items),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceList extends StatefulWidget {
  const _SourceList({required this.items});
  final List<MangaSource> items;

  @override
  State<_SourceList> createState() => _SourceListState();
}

class _SourceListState extends State<_SourceList> {
  final _search = TextEditingController();
  String _language = 'All';
  bool _showBroken = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languages = widget.items.map((e) => e.language ?? 'Unknown').toSet().toList()..sort();
    final filtered = widget.items.where((source) {
      final query = _search.text.trim().toLowerCase();
      final matchesQuery = source.name.toLowerCase().contains(query) ||
          source.id.toLowerCase().contains(query) ||
          (source.language ?? '').toLowerCase().contains(query);
      final matchesLanguage = _language == 'All' || source.language == _language;
      final matchesHealth = _showBroken || !source.isBroken;
      return matchesQuery && matchesLanguage && matchesHealth;
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Find a source',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _language,
                decoration: const InputDecoration(labelText: 'Language', border: OutlineInputBorder()),
                items: ['All', ...languages].map((value) => DropdownMenuItem(
                  value: value,
                  child: Text(value == 'All' ? 'All languages' : value),
                )).toList(),
                onChanged: (value) => setState(() => _language = value ?? 'All'),
              ),
            ),
            const SizedBox(width: 10),
            FilterChip(
              label: const Text('Show broken'),
              selected: _showBroken,
              onSelected: (value) => setState(() => _showBroken = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('${filtered.length} of ${widget.items.length} sources',
            style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        if (widget.items.isEmpty)
          const _StatusCard(
            icon: Icons.extension_off,
            title: 'No sources returned',
            message: 'The parser library returned an empty source registry.',
            warning: true,
          )
        else if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No matching sources.')),
          )
        else
          ...filtered.map((source) => Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(source.name.isEmpty ? '?' : source.name.substring(0, 1).toUpperCase()),
              ),
              title: Text(source.name),
              subtitle: Text('${source.language ?? "Unknown"} • ${source.contentType.name}'),
              trailing: source.isBroken
                  ? const Tooltip(message: 'Parser is marked as broken', child: Icon(Icons.warning_amber, color: Colors.orange))
                  : const Icon(Icons.chevron_right),
              enabled: !source.isBroken,
              onTap: source.isBroken ? null : () => context.push('/sources/${Uri.encodeComponent(source.id)}'),
            ),
          )),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.message,
    this.warning = false,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool warning;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: warning ? colors.tertiary : colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(message, style: Theme.of(context).textTheme.bodySmall),
                if (detail != null) ...[
                  const SizedBox(height: 6),
                  Text(detail!, style: Theme.of(context).textTheme.labelSmall),
                ],
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/source_providers.dart';
import '../domain/parser_contracts.dart';

class SourcesScreen extends ConsumerStatefulWidget {
  const SourcesScreen({super.key});

  @override
  ConsumerState<SourcesScreen> createState() => _SourcesScreenState();
}

class _SourcesScreenState extends ConsumerState<SourcesScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String _filter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final capabilities = ref.watch(parserCapabilitiesProvider);
    final sources = ref.watch(mangaSourcesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manga Sources'),
        actions: [
          IconButton(
            tooltip: 'Refresh sources',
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
          await ref.read(mangaSourcesProvider.future).catchError((_) => <MangaSource>[]);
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
                    ? '${value.sourceCount} sources available'
                    : 'Parser engine not connected',
                message: value.integrated
                    ? 'The native parser runtime is ready on ${value.platform}.'
                    : (value.message ??
                        'The 900+ Kotatsu sources are provided by a separate Kotlin/JVM parser library. '
                        'The Flutter source manager is ready, but the parser runtime still needs to be connected.'),
                warning: !value.integrated,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search sources by name or language',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'All', label: Text('All')),
                ButtonSegment(value: 'Enabled', label: Text('Enabled')),
                ButtonSegment(value: 'Disabled', label: Text('Disabled')),
              ],
              selected: {_filter},
              onSelectionChanged: (selection) => setState(() => _filter = selection.first),
            ),
            const SizedBox(height: 12),
            sources.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => _StatusCard(
                icon: Icons.cloud_off,
                title: 'Unable to load sources',
                message: error.toString(),
                warning: true,
              ),
              data: (items) {
                final filtered = items.where((source) {
                  final matchesQuery = source.name.toLowerCase().contains(_query) ||
                      (source.language ?? '').toLowerCase().contains(_query);
                  final matchesFilter = _filter == 'All' ||
                      (_filter == 'Enabled' && source.isEnabled) ||
                      (_filter == 'Disabled' && !source.isEnabled);
                  return matchesQuery && matchesFilter;
                }).toList()
                  ..sort((a, b) {
                    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
                    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
                  });

                if (items.isEmpty) {
                  return const _StatusCard(
                    icon: Icons.extension,
                    title: 'No parser sources returned',
                    message: 'The native parser runtime has not supplied a source catalogue yet.',
                    warning: true,
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${filtered.length} of ${items.length} sources',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    ...filtered.map((source) => _SourceTile(source: source)),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.title,
    required this.message,
    this.warning = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool warning;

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
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.source});
  final MangaSource source;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: CircleAvatar(child: Text(source.name.isEmpty ? '?' : source.name[0].toUpperCase())),
      title: Text(source.name),
      subtitle: Text([
        if (source.language?.isNotEmpty == true) source.language!,
        source.contentType.name,
        if (!source.isWorking) 'Reported unavailable',
      ].join(' • ')),
      trailing: Wrap(
        spacing: 4,
        children: [
          if (source.isNsfw) const Icon(Icons.visibility_off_outlined, size: 18),
          if (source.isPinned) const Icon(Icons.push_pin_outlined, size: 18),
          Icon(source.isEnabled ? Icons.check_circle : Icons.pause_circle_outline,
              color: source.isEnabled ? Colors.green : Theme.of(context).disabledColor),
        ],
      ),
    ),
  );
}

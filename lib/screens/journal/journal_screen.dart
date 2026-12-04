import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../data/models/journal_entry.dart';
import '../../providers/journal_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import 'journal_form_screen.dart';

/// Daftar entri psychology journal.
class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JournalProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Jurnal Psikologi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const JournalFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tulis'),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.entries.isEmpty
              ? const EmptyState(
                  icon: Icons.psychology_outlined,
                  title: 'Jurnal masih kosong',
                  message:
                      'Tulis refleksi, emosi, dan pelajaran dari sesi trading Anda.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: provider.entries.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, indent: 16),
                  itemBuilder: (ctx, i) {
                    final e = provider.entries[i];
                    return _tile(context, e);
                  },
                ),
    );
  }

  Widget _tile(BuildContext context, JournalEntry e) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(e.firestoreId),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => showConfirmDialog(
        context,
        title: 'Hapus entri',
        message: 'Hapus entri "${e.title}"?',
      ),
      onDismissed: (_) =>
          context.read<JournalProvider>().remove(e.firestoreId!),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title:
            Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(Fmt.date(e.date), style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                if (e.mood != null) _chip(e.mood!, scheme),
                _chip('Disiplin ${e.discipline}/5', scheme),
              ],
            ),
          ],
        ),
        trailing: Text(e.content,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => JournalFormScreen(entry: e)),
        ),
      ),
    );
  }

  Widget _chip(String label, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primary.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, color: scheme.primary)),
    );
  }
}

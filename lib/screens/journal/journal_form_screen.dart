import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../data/models/journal_entry.dart';
import '../../providers/journal_provider.dart';

/// Form tambah/edit entri psychology journal.
class JournalFormScreen extends StatefulWidget {
  final JournalEntry? entry;
  const JournalFormScreen({super.key, this.entry});

  @override
  State<JournalFormScreen> createState() => _JournalFormScreenState();
}

class _JournalFormScreenState extends State<JournalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _content;
  late final TextEditingController _lessons;
  late DateTime _date;
  String? _mood;
  int _discipline = 3;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _title = TextEditingController(text: e?.title ?? '');
    _content = TextEditingController(text: e?.content ?? '');
    _lessons = TextEditingController(text: e?.lessons ?? '');
    _date = e?.date ?? DateTime.now();
    _mood = e?.mood;
    _discipline = e?.discipline ?? 3;
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    _lessons.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Entri' : 'Entri Baru'),
        actions: [
          TextButton(onPressed: _save, child: const Text('Simpan')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal',
                  suffixIcon: Icon(Icons.event),
                ),
                child: Text(Fmt.date(_date)),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Judul'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            InputDecorator(
              decoration: const InputDecoration(labelText: 'Suasana hati'),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _mood,
                  isExpanded: true,
                  hint: const Text('Pilih suasana hati'),
                  items: kMoodOptions
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => setState(() => _mood = v),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Skor Disiplin: $_discipline / 5',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Slider(
              value: _discipline.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_discipline',
              onChanged: (v) => setState(() => _discipline = v.round()),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _content,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Refleksi',
                alignLabelWithHint: true,
                hintText: 'Apa yang terjadi? Bagaimana perasaan Anda?',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lessons,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Pelajaran (opsional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEditing ? 'Simpan Perubahan' : 'Simpan Entri'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<JournalProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final entry = JournalEntry(
      id: widget.entry?.id,
      date: _date,
      title: _title.text.trim(),
      content: _content.text.trim(),
      mood: _mood,
      discipline: _discipline,
      lessons:
          _lessons.text.trim().isEmpty ? null : _lessons.text.trim(),
      createdAt: widget.entry?.createdAt,
    );

    await provider.save(entry);
    messenger.showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Entri diperbarui' : 'Entri disimpan')),
    );
    navigator.pop();
  }
}

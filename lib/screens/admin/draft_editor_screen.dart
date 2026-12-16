import 'package:flutter/material.dart';

import '../../models/news_draft.dart';

class DraftEditorScreen extends StatefulWidget {
  final NewsDraft? draft;
  const DraftEditorScreen({super.key, this.draft});

  @override
  State<DraftEditorScreen> createState() => _DraftEditorScreenState();
}

class _DraftEditorScreenState extends State<DraftEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _summary;
  late final TextEditingController _content;
  late final TextEditingController _author;
  late final TextEditingController _sourceName;
  late final TextEditingController _sourceUrl;
  String _categoryId = 'politics';
  String _regionId = 'nigeria';
  bool _isExternal = false;

  @override
  void initState() {
    super.initState();
    final d = widget.draft;
    _title = TextEditingController(text: d?.title ?? '');
    _summary = TextEditingController(text: d?.summary ?? '');
    _content = TextEditingController(text: d?.content ?? '');
    _author = TextEditingController(text: d?.author ?? 'Editor Desk');
    _sourceName = TextEditingController(text: d?.sourceName ?? 'Globe Radio Newsroom');
    _sourceUrl = TextEditingController(text: d?.sourceUrl ?? '');
    _categoryId = d?.categoryId ?? 'politics';
    _regionId = d?.regionId ?? 'nigeria';
    _isExternal = (d?.sourceUrl?.trim().isNotEmpty ?? false) ||
        ((d?.sourceName ?? '').trim().isNotEmpty && d?.sourceName.trim() != 'Globe Radio Newsroom');
  }

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _content.dispose();
    _author.dispose();
    _sourceName.dispose();
    _sourceUrl.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final summary = _summary.text.trim();
    final content = _content.text.trim();
    final author = _author.text.trim();
    final sourceName = _sourceName.text.trim();
    final sourceUrl = _sourceUrl.text.trim();

    if (title.isEmpty || summary.isEmpty || content.isEmpty || author.isEmpty || sourceName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields.')));
      return;
    }
    if (_isExternal && sourceUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Source link is required for external/aggregated stories.')));
      return;
    }

    final now = DateTime.now();
    final id = widget.draft?.id ?? 'draft-${now.millisecondsSinceEpoch}';
    final draft = NewsDraft(
      id: id,
      title: title,
      summary: summary,
      content: content,
      categoryId: _categoryId,
      regionId: _regionId,
      sourceName: sourceName,
      sourceUrl: sourceUrl.isEmpty ? null : sourceUrl,
      author: author,
      status: widget.draft?.status ?? 'draft',
      language: widget.draft?.language ?? 'en',
      targetLanguage: widget.draft?.targetLanguage ?? 'ha',
      translatedTitle: widget.draft?.translatedTitle,
      translatedSummary: widget.draft?.translatedSummary,
      translatedContent: widget.draft?.translatedContent,
      supervisorNote: widget.draft?.supervisorNote,
      updatedAt: now,
    );
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.draft == null ? 'New Draft' : 'Edit Draft'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title *', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _summary, decoration: const InputDecoration(labelText: 'Summary *', border: OutlineInputBorder()), maxLines: 2),
          const SizedBox(height: 12),
          TextField(controller: _content, decoration: const InputDecoration(labelText: 'Content *', border: OutlineInputBorder()), maxLines: 8),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _regionId,
            decoration: const InputDecoration(labelText: 'Region *', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'nigeria', child: Text('Nigeria')),
              DropdownMenuItem(value: 'africa', child: Text('Africa')),
              DropdownMenuItem(value: 'international', child: Text('International')),
            ],
            onChanged: (v) => setState(() => _regionId = v ?? 'nigeria'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'politics', child: Text('Politics')),
              DropdownMenuItem(value: 'economics', child: Text('Economics')),
              DropdownMenuItem(value: 'sports', child: Text('Sports')),
              DropdownMenuItem(value: 'pan_african', child: Text('Pan-Africanist')),
              DropdownMenuItem(value: 'entertainment', child: Text('Entertainment')),
              DropdownMenuItem(value: 'local', child: Text('Local')),
            ],
            onChanged: (v) => setState(() => _categoryId = v ?? 'politics'),
          ),
          const SizedBox(height: 12),
          TextField(controller: _author, decoration: const InputDecoration(labelText: 'Author / Desk name *', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('External / aggregated story'),
            subtitle: const Text('Requires source link and attribution'),
            value: _isExternal,
            onChanged: (v) => setState(() => _isExternal = v),
          ),
          TextField(controller: _sourceName, decoration: const InputDecoration(labelText: 'Source name *', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(
            controller: _sourceUrl,
            decoration: InputDecoration(
              labelText: _isExternal ? 'Source URL *' : 'Source URL (optional)',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Save draft')),
        ],
      ),
    );
  }
}

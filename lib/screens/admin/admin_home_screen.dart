import 'package:flutter/material.dart';

import '../../models/admin_role.dart';
import '../../models/news_draft.dart';
import '../../services/local_draft_store.dart';
import '../../widgets/app_logo.dart';
import 'draft_editor_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final LocalDraftStore _store = LocalDraftStore();
  AdminRole _role = AdminRole.editor;
  String _statusFilter = 'all';
  List<NewsDraft> _drafts = [];
  bool _loading = true;

  static const _statusOptions = <String>[
    'all',
    'draft',
    'in_review',
    'changes_requested',
    'approved',
    'needs_translation',
    'translation_review',
    'translated',
    'published',
  ];

  static const _languages = <Map<String, String>>[
    {'code': 'en', 'name': 'English'},
    {'code': 'ha', 'name': 'Hausa'},
    {'code': 'ig', 'name': 'Igbo'},
    {'code': 'yo', 'name': 'Yoruba'},
    {'code': 'sw', 'name': 'Swahili'},
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final drafts = await _store.loadDrafts();
    if (!mounted) return;
    setState(() {
      _drafts = drafts;
      _loading = false;
    });
  }

  Future<void> _saveDraft(NewsDraft draft) async {
    await _store.upsertDraft(draft);
    await _load();
  }

  String _statusLabel(String status) => switch (status) {
        'all' => 'All',
        'draft' => 'Draft',
        'in_review' => 'In Review',
        'changes_requested' => 'Changes Requested',
        'approved' => 'Approved',
        'published' => 'Published',
        'needs_translation' => 'Needs Translation',
        'translation_review' => 'Translation Review',
        'translated' => 'Translated',
        _ => status,
      };

  String _langName(String code) {
    return _languages.firstWhere(
      (l) => l['code'] == code,
      orElse: () => {'code': code, 'name': code.toUpperCase()},
    )['name']!;
  }

  Color _statusColor(BuildContext context, String status) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      'published' => Colors.green,
      'approved' => Colors.teal,
      'in_review' => Colors.orange,
      'changes_requested' => Colors.redAccent,
      'needs_translation' => Colors.purple,
      'translation_review' => Colors.indigo,
      'translated' => Colors.blue,
      _ => scheme.outline,
    };
  }

  bool _canEdit(NewsDraft d) =>
      _role == AdminRole.editor && (d.status == 'draft' || d.status == 'in_review' || d.status == 'changes_requested');
  bool _canSubmitForReview(NewsDraft d) =>
      _role == AdminRole.editor && (d.status == 'draft' || d.status == 'changes_requested');
  bool _canApprove(NewsDraft d) => _role == AdminRole.supervisor && d.status == 'in_review';
  bool _canSendBack(NewsDraft d) => _role == AdminRole.supervisor && d.status == 'in_review';
  bool _canPublish(NewsDraft d) =>
      (_role == AdminRole.supervisor && (d.status == 'approved' || d.status == 'translated' || d.status == 'translation_review')) ||
      (_role == AdminRole.editor && (d.status == 'draft' || d.status == 'in_review' || d.status == 'approved' || d.status == 'translated'));
  bool _canRequestTranslation(NewsDraft d) =>
      _role == AdminRole.supervisor && (d.status == 'approved' || d.status == 'published');
  bool _canTranslate(NewsDraft d) =>
      _role == AdminRole.translator && (d.status == 'needs_translation' || d.status == 'translation_review');
  bool _canApproveTranslation(NewsDraft d) => _role == AdminRole.supervisor && d.status == 'translation_review';

  Future<void> _openEditor({NewsDraft? draft}) async {
    final result = await Navigator.of(context).push<NewsDraft>(
      MaterialPageRoute(builder: (_) => DraftEditorScreen(draft: draft)),
    );
    if (result != null) await _saveDraft(result);
  }

  Future<void> _sendBack(NewsDraft draft) async {
    final ctrl = TextEditingController(text: draft.supervisorNote ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send back to editor'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Note to editor (required)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Send back')),
        ],
      ),
    );
    if (ok == true) {
      if (ctrl.text.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a note for the editor.')));
        }
      } else {
        await _saveDraft(draft.copyWith(status: 'changes_requested', supervisorNote: ctrl.text.trim(), updatedAt: DateTime.now()));
      }
    }
    ctrl.dispose();
  }

  Future<void> _requestTranslation(NewsDraft draft) async {
    String lang = draft.targetLanguage;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: const Text('Request translation'),
          content: DropdownButtonFormField<String>(
            initialValue: lang,
            decoration: const InputDecoration(labelText: 'Target language', border: OutlineInputBorder()),
            items: _languages
                .where((l) => l['code'] != 'en')
                .map((l) => DropdownMenuItem(value: l['code']!, child: Text(l['name']!)))
                .toList(),
            onChanged: (v) => setLocalState(() => lang = v ?? lang),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Request')),
          ],
        ),
      ),
    );
    if (ok == true) {
      await _saveDraft(draft.copyWith(status: 'needs_translation', targetLanguage: lang, updatedAt: DateTime.now()));
    }
  }

  Future<void> _openTranslator(NewsDraft draft) async {
    final titleCtrl = TextEditingController(text: draft.translatedTitle ?? '');
    final summaryCtrl = TextEditingController(text: draft.translatedSummary ?? '');
    final contentCtrl = TextEditingController(text: draft.translatedContent ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Translate to ${_langName(draft.targetLanguage)}'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Original (${_langName(draft.language)}): ${draft.title}', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Translated title *', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: summaryCtrl, decoration: const InputDecoration(labelText: 'Translated summary', border: OutlineInputBorder()), maxLines: 2),
                const SizedBox(height: 10),
                TextField(controller: contentCtrl, decoration: const InputDecoration(labelText: 'Translated content *', border: OutlineInputBorder()), maxLines: 7),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Submit to translation review')),
        ],
      ),
    );
    if (saved == true) {
      if (titleCtrl.text.trim().isEmpty || contentCtrl.text.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Translated title and content are required.')));
        }
      } else {
        await _saveDraft(draft.copyWith(
          translatedTitle: titleCtrl.text.trim(),
          translatedSummary: summaryCtrl.text.trim(),
          translatedContent: contentCtrl.text.trim(),
          status: 'translation_review',
          updatedAt: DateTime.now(),
        ));
      }
    }
    titleCtrl.dispose();
    summaryCtrl.dispose();
    contentCtrl.dispose();
  }

  List<String> _tasksForRole() => switch (_role) {
        AdminRole.supervisor => [
            'Review drafts submitted by editors',
            'Approve or send back with a note',
            'Review translations and mark as translated',
            'Publish approved/translated stories',
            'Request translation (Hausa/Igbo/Yoruba/Swahili)',
          ],
        AdminRole.editor => [
            'Create news drafts (required fields enforced)',
            'Edit drafts and fix requested changes',
            'Submit drafts for review or publish directly',
            'Source link required for external/aggregated stories',
          ],
        AdminRole.translator => [
            'Open stories marked "Needs Translation"',
            'Translate into assigned target language',
            'Submit translation to Translation Review',
          ],
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _statusFilter == 'all' ? _drafts : _drafts.where((d) => d.status == _statusFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 30),
            SizedBox(width: 10),
            Text('Admin Workspace (No Login Yet)'),
          ],
        ),
        actions: [
          if (_role == AdminRole.editor)
            IconButton(tooltip: 'Create draft', onPressed: () => _openEditor(), icon: const Icon(Icons.add)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Select role (temporary mock access)', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AdminRole.values.map((role) {
                    return ChoiceChip(label: Text(role.label), selected: _role == role, onSelected: (_) => setState(() => _role = role));
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Text(_role.description, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Tasks', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      for (final task in _tasksForRole())
                        Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('• '), Expanded(child: Text(task))])),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _statusFilter,
                  decoration: const InputDecoration(labelText: 'Filter by status', border: OutlineInputBorder()),
                  items: _statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(_statusLabel(s)))).toList(),
                  onChanged: (v) => setState(() => _statusFilter = v ?? 'all'),
                ),
                const SizedBox(height: 16),
                Text('Stories / Drafts', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                for (final draft in filtered)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(draft.title.isEmpty ? '(Untitled draft)' : draft.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: _statusColor(context, draft.status).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                            child: Text(_statusLabel(draft.status), style: theme.textTheme.labelSmall?.copyWith(color: _statusColor(context, draft.status), fontWeight: FontWeight.w700)),
                          ),
                        ]),
                        const SizedBox(height: 6),
                        Text('${draft.regionId.toUpperCase()} • ${draft.categoryId} • ${_langName(draft.language)}${draft.status == 'needs_translation' || draft.status == 'translated' ? ' → ${_langName(draft.targetLanguage)}' : ''} • ${draft.author}', style: theme.textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(draft.summary.isEmpty ? '(No summary)' : draft.summary, style: theme.textTheme.bodyMedium),
                        if (draft.supervisorNote != null && draft.supervisorNote!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Supervisor note: ${draft.supervisorNote}', style: theme.textTheme.bodySmall?.copyWith(color: Colors.redAccent)),
                        ],
                        const SizedBox(height: 10),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          if (_canEdit(draft)) OutlinedButton(onPressed: () => _openEditor(draft: draft), child: const Text('Edit')),
                          if (_canSubmitForReview(draft))
                            FilledButton.tonal(onPressed: () => _saveDraft(draft.copyWith(status: 'in_review', clearSupervisorNote: false, updatedAt: DateTime.now())), child: const Text('Submit for review')),
                          if (_canSendBack(draft)) OutlinedButton(onPressed: () => _sendBack(draft), child: const Text('Send back')),
                          if (_canApprove(draft))
                            FilledButton(onPressed: () => _saveDraft(draft.copyWith(status: 'approved', updatedAt: DateTime.now())), child: const Text('Approve')),
                          if (_canApproveTranslation(draft))
                            FilledButton.tonal(onPressed: () => _saveDraft(draft.copyWith(status: 'translated', updatedAt: DateTime.now())), child: const Text('Approve translation')),
                          if (_canPublish(draft))
                            FilledButton(onPressed: () => _saveDraft(draft.copyWith(status: 'published', updatedAt: DateTime.now())), child: const Text('Publish')),
                          if (_canRequestTranslation(draft)) OutlinedButton(onPressed: () => _requestTranslation(draft), child: const Text('Request translation')),
                          if (_canTranslate(draft)) FilledButton.tonal(onPressed: () => _openTranslator(draft), child: const Text('Translate / Submit')),
                        ]),
                      ]),
                    ),
                  ),
                const SizedBox(height: 20),
                Text('Note: Temporary local mock workspace (no real login). Connect Supabase/Auth later for real accounts and permissions.', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
    );
  }
}

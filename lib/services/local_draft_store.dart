import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/news_draft.dart';

class LocalDraftStore {
  static const _key = 'admin_drafts_v1';

  Future<List<NewsDraft>> loadDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) {
      final seeded = _seed();
      await saveDrafts(seeded);
      return seeded;
    }
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(NewsDraft.fromJson)
          .toList();
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    } catch (_) {
      final seeded = _seed();
      await saveDrafts(seeded);
      return seeded;
    }
  }

  Future<void> saveDrafts(List<NewsDraft> drafts) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(drafts.map((d) => d.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  Future<void> upsertDraft(NewsDraft draft) async {
    final drafts = await loadDrafts();
    final index = drafts.indexWhere((d) => d.id == draft.id);
    if (index >= 0) {
      drafts[index] = draft;
    } else {
      drafts.insert(0, draft);
    }
    await saveDrafts(drafts);
  }

  List<NewsDraft> _seed() {
    final now = DateTime.now();
    return [
      NewsDraft(
        id: 'draft-1',
        title: 'Sample: Lagos community road project update',
        summary: 'Editor draft example for Nigeria local news.',
        content: 'Draft story content goes here. Editor can verify facts and submit for review.',
        categoryId: 'local',
        regionId: 'nigeria',
        sourceName: 'Globe Radio Newsroom',
        sourceUrl: null,
        author: 'Editor Desk',
        status: 'draft',
        language: 'en',
        updatedAt: now,
      ),
      NewsDraft(
        id: 'draft-2',
        title: 'Sample: African markets weekly roundup',
        summary: 'Awaiting supervisor approval.',
        content: 'This draft is ready for supervisor review before publishing.',
        categoryId: 'economics',
        regionId: 'africa',
        sourceName: 'Globe Radio Newsroom',
        sourceUrl: null,
        author: 'Editor Desk',
        status: 'in_review',
        language: 'en',
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      NewsDraft(
        id: 'draft-3',
        title: 'Sample: International climate summit brief',
        summary: 'Approved story waiting for translation.',
        content: 'Approved story. Translator can prepare Hausa/Yoruba/Igbo/French version.',
        categoryId: 'politics',
        regionId: 'international',
        sourceName: 'Globe Radio Newsroom',
        sourceUrl: null,
        author: 'Editor Desk',
        status: 'needs_translation',
        language: 'en',
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
    ];
  }
}

class NewsDraft {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String categoryId;
  final String regionId;
  final String sourceName;
  final String? sourceUrl;
  final String author;
  final String status; // draft, in_review, changes_requested, approved, published, needs_translation, translated
  final String language; // source language
  final String targetLanguage; // translation target language
  final String? translatedTitle;
  final String? translatedSummary;
  final String? translatedContent;
  final String? supervisorNote;
  final DateTime updatedAt;

  const NewsDraft({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.categoryId,
    required this.regionId,
    required this.sourceName,
    required this.sourceUrl,
    required this.author,
    required this.status,
    required this.language,
    required this.updatedAt,
    this.targetLanguage = 'ha',
    this.translatedTitle,
    this.translatedSummary,
    this.translatedContent,
    this.supervisorNote,
  });

  NewsDraft copyWith({
    String? title,
    String? summary,
    String? content,
    String? categoryId,
    String? regionId,
    String? sourceName,
    String? sourceUrl,
    String? author,
    String? status,
    String? language,
    String? targetLanguage,
    String? translatedTitle,
    String? translatedSummary,
    String? translatedContent,
    String? supervisorNote,
    bool clearSupervisorNote = false,
    DateTime? updatedAt,
  }) {
    return NewsDraft(
      id: id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      categoryId: categoryId ?? this.categoryId,
      regionId: regionId ?? this.regionId,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      author: author ?? this.author,
      status: status ?? this.status,
      language: language ?? this.language,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      translatedTitle: translatedTitle ?? this.translatedTitle,
      translatedSummary: translatedSummary ?? this.translatedSummary,
      translatedContent: translatedContent ?? this.translatedContent,
      supervisorNote: clearSupervisorNote ? null : (supervisorNote ?? this.supervisorNote),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'content': content,
        'categoryId': categoryId,
        'regionId': regionId,
        'sourceName': sourceName,
        'sourceUrl': sourceUrl,
        'author': author,
        'status': status,
        'language': language,
        'targetLanguage': targetLanguage,
        'translatedTitle': translatedTitle,
        'translatedSummary': translatedSummary,
        'translatedContent': translatedContent,
        'supervisorNote': supervisorNote,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NewsDraft.fromJson(Map<String, dynamic> json) {
    return NewsDraft(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      summary: (json['summary'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      categoryId: (json['categoryId'] ?? 'politics').toString(),
      regionId: (json['regionId'] ?? 'nigeria').toString(),
      sourceName: (json['sourceName'] ?? 'Globe Radio Newsroom').toString(),
      sourceUrl: json['sourceUrl']?.toString(),
      author: (json['author'] ?? '').toString(),
      status: (json['status'] ?? 'draft').toString(),
      language: (json['language'] ?? 'en').toString(),
      targetLanguage: (json['targetLanguage'] ?? 'ha').toString(),
      translatedTitle: json['translatedTitle']?.toString(),
      translatedSummary: json['translatedSummary']?.toString(),
      translatedContent: json['translatedContent']?.toString(),
      supervisorNote: json['supervisorNote']?.toString(),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

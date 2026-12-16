enum AdminRole {
  supervisor,
  editor,
  translator,
}

extension AdminRoleX on AdminRole {
  String get label => switch (this) {
        AdminRole.supervisor => 'Managing Supervisor',
        AdminRole.editor => 'Editor',
        AdminRole.translator => 'Translator',
      };

  String get description => switch (this) {
        AdminRole.supervisor => 'Approves/publishes stories, manages workflow and settings.',
        AdminRole.editor => 'Creates and edits drafts, submits stories for review.',
        AdminRole.translator => 'Translates approved stories and submits translations for review.',
      };
}

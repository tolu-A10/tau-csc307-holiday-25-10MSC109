import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:offline_notes_manager/models/note.dart';
import 'package:offline_notes_manager/utils/storage_helper.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final note = Note(
    id: '1',
    title: 'Shopping List',
    content: 'Buy groceries',
    isTask: false,
    updatedAt: DateTime(2026, 12, 30),
  );

  group('Note Model Tests', () {
    test('Converts note to JSON and back', () {
      final restored = Note.fromJson(note.toJson());

      expect(restored.id, note.id);
      expect(restored.title, note.title);
      expect(restored.content, note.content);
      expect(restored.isTask, note.isTask);
    });

    test('Updates note using copyWith', () {
      final updated = note.copyWith(
        title: 'Updated Shopping List',
        isPinned: true,
      );

      expect(updated.title, 'Updated Shopping List');
      expect(updated.isPinned, true);
      expect(updated.id, note.id);
    });
  });

  group('Note Storage Tests', () {
    test('Saves and loads notes successfully', () async {
      await StorageHelper.saveNotes([note]);

      final restored = await StorageHelper.loadNotes();

      expect(restored.length, 1);
      expect(restored.first.title, 'Shopping List');
      expect(restored.first.content, 'Buy groceries');
    });

    test('Returns empty list when storage is empty', () async {
      final result = await StorageHelper.loadNotes();

      expect(result, isEmpty);
    });
  });
}

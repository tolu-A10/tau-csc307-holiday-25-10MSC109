import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class StorageHelper {
  static const String _storageKey = 'saved_notes';

  static Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString(_storageKey);

    if (data == null) {
      return [];
    }

    final List<dynamic> decodedData = jsonDecode(data);

    return decodedData.map((item) {
      return Note.fromJson(item);
    }).toList();
  }

  static Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();

    final String encodedData = jsonEncode(
      notes.map((note) => note.toJson()).toList(),
    );

    await prefs.setString(_storageKey, encodedData);
  }
}

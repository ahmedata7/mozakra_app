import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note_item.dart';

class NotesLocalStorage {
  static const String _notesKey = 'notes_items_v1';

  Future<List<NoteItem>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notesKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = json.decode(raw);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(NoteItem.fromMap)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveNotes(List<NoteItem> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = json.encode(notes.map((n) => n.toMap()).toList());
    await prefs.setString(_notesKey, raw);
  }
}

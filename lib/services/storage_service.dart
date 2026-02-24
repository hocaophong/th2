import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

class StorageService {
  static const String _kNotesKey = 'smart_notes_v1';

  final SharedPreferences _prefs;

  StorageService._(this._prefs);

  static Future<StorageService> getInstance() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  List<Note> loadNotes() {
    final jsonString = _prefs.getString(_kNotesKey);
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      final List<dynamic> arr = jsonDecode(jsonString) as List<dynamic>;
      return arr.map((e) => Note.fromMap(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> saveNotes(List<Note> notes) async {
    final arr = notes.map((n) => n.toMap()).toList();
    final jsonString = jsonEncode(arr);
    return _prefs.setString(_kNotesKey, jsonString);
  }

  Future<bool> addOrUpdate(Note note) async {
    final notes = loadNotes();
    final idx = notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      notes[idx] = note;
    } else {
      notes.insert(0, note);
    }
    return saveNotes(notes);
  }

  Future<bool> delete(String id) async {
    final notes = loadNotes();
    notes.removeWhere((n) => n.id == id);
    return saveNotes(notes);
  }
}

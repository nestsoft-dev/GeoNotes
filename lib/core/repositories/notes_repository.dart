import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../model/note.dart';

class NotesRepository {
  static const String _boxName = 'notes';
  static Box<String>? _box;
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized && _box != null) {
      return;
    }
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
    _isInitialized = true;
  }

  Box<String> get box {
    if (_box == null || !_isInitialized) {
      throw Exception(
        'Repository not initialized. Call NotesRepository.init() first.',
      );
    }
    return _box!;
  }

  /// Get all notes
  List<Note> getAllNotes() {
    final notes = <Note>[];
    for (var key in box.keys) {
      try {
        final jsonString = box.get(key);
        if (jsonString != null) {
          final json = jsonDecode(jsonString) as Map<String, dynamic>;
          notes.add(Note.fromJson(json));
        }
      } catch (e) {
        // Skip invalid entries
        continue;
      }
    }
    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notes;
  }

  /// Get a note by ID
  Note? getNoteById(String id) {
    final jsonString = box.get(id);
    if (jsonString == null) return null;
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return Note.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Save a note
  Future<void> saveNote(Note note) async {
    final jsonString = jsonEncode(note.toJson());
    await box.put(note.id, jsonString);
  }

  /// Delete a note
  Future<void> deleteNote(String id) async {
    await box.delete(id);
  }

  /// Search notes by title or content
  List<Note> searchNotes(String query) {
    final lowerQuery = query.toLowerCase();
    return getAllNotes().where((note) {
      return note.title.toLowerCase().contains(lowerQuery) ||
          note.content.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Clear all notes
  Future<void> clearAllNotes() async {
    await box.clear();
  }
}

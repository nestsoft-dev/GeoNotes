import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../model/note.dart';
import '../repositories/notes_repository.dart';
import '../services/location_service.dart';

final notesRepositoryProvider = Provider<NotesRepository>((ref) {
  return NotesRepository();
});

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final notesProvider = StateNotifierProvider<NotesNotifier, List<Note>>((ref) {
  final repository = ref.watch(notesRepositoryProvider);
  return NotesNotifier(repository);
});

class NotesNotifier extends StateNotifier<List<Note>> {
  final NotesRepository _repository;

  NotesNotifier(this._repository) : super([]) {
    loadNotes();
  }

  void loadNotes() {
    state = _repository.getAllNotes();
  }

  Future<void> addNote({
    required String title,
    required String content,
    required double latitude,
    required double longitude,
  }) async {
    final note = Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.now(),
    );

    await _repository.saveNote(note);
    loadNotes();
  }

  Future<void> deleteNote(String id) async {
    await _repository.deleteNote(id);
    loadNotes();
  }

  List<Note> searchNotes(String query) {
    if (query.isEmpty) {
      return state;
    }
    return _repository.searchNotes(query);
  }

  void refresh() {
    loadNotes();
  }
}

final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredNotesProvider = Provider<List<Note>>((ref) {
  final notes = ref.watch(notesProvider);
  final query = ref.watch(searchQueryProvider);
  
  if (query.isEmpty) {
    return notes;
  }
  
  return notes.where((note) {
    final lowerQuery = query.toLowerCase();
    return note.title.toLowerCase().contains(lowerQuery) ||
        note.content.toLowerCase().contains(lowerQuery);
  }).toList();
});


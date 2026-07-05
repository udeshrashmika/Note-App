import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/note_model.dart';
import '../data/repositories/note_repository.dart';
import 'auth_provider.dart';

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return NoteRepository(apiClient);
});

class NotesNotifier extends AsyncNotifier<List<NoteModel>> {
  @override
  Future<List<NoteModel>> build() async {
    final repository = ref.watch(noteRepositoryProvider);
    return await repository.fetchNotes();
  }

  Future<void> refreshNotes() async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(noteRepositoryProvider);
      final notes = await repository.fetchNotes();
      state = AsyncData(notes);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> addNote(String title, String body) async {
    try {
      final repository = ref.read(noteRepositoryProvider);
      final newNote = await repository.createNote(title, body);

      final currentNotes = state.value ?? [];
      state = AsyncData([newNote, ...currentNotes]);
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  Future<void> editNote(String id, String title, String body) async {
    try {
      final repository = ref.read(noteRepositoryProvider);
      final updatedNote = await repository.updateNote(id, title, body);

      final currentNotes = state.value ?? [];
      state = AsyncData(
        currentNotes.map((note) => note.id == id ? updatedNote : note).toList(),
      );
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  Future<void> removeNote(String id) async {
    try {
      final repository = ref.read(noteRepositoryProvider);
      await repository.deleteNote(id);

      final currentNotes = state.value ?? [];
      state = AsyncData(currentNotes.where((note) => note.id != id).toList());
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }
}

final notesProvider = AsyncNotifierProvider<NotesNotifier, List<NoteModel>>(
  NotesNotifier.new,
);

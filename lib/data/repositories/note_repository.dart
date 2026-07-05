import '../models/note_model.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class NoteRepository {
  final ApiClient _apiClient;

  NoteRepository(this._apiClient);

  Future<List<NoteModel>> fetchNotes() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.notes);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return NoteModel.fromJsonList(data);
      }
      throw Exception("Failed to load notes from backend");
    } catch (e) {
      print("Fetch Notes Error: $e");
      rethrow;
    }
  }

  Future<NoteModel> createNote(String title, String body) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.notes,
        data: {'title': title, 'body': body},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return NoteModel.fromJson(response.data);
      }
      throw Exception("Failed to generate note");
    } catch (e) {
      print("Create Note Error: $e");
      rethrow;
    }
  }

  Future<NoteModel> updateNote(String id, String title, String body) async {
    try {
      final response = await _apiClient.dio.put(
        ApiEndpoints.noteById(id),
        data: {'title': title, 'body': body},
      );

      if (response.statusCode == 200) {
        return NoteModel.fromJson(response.data);
      }
      throw Exception("Failed to update target note");
    } catch (e) {
      print("Update Note Error: $e");
      rethrow;
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      final response = await _apiClient.dio.delete(ApiEndpoints.noteById(id));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception("Failed to drop note from backend");
      }
    } catch (e) {
      print("Delete Note Error: $e");
      rethrow;
    }
  }
}

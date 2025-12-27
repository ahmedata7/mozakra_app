import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../ui_screens/notes/models/note_model.dart';
import 'auth_service.dart';

class NotesService {
  static const String _baseUrl = 'https://mozakra-production.up.railway.app/api';

  final AuthService _authService;
  late final Dio _dio;

  NotesService({AuthService? authService})
      : _authService = authService ?? AuthService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        validateStatus: (status) => true,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _authService.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  /// ================= GET NOTES =================
  Future<List<Note>> getUserNotes() async {
    debugPrint('Fetching notes from API...');
    final response = await _dio.get('/get-notes');

    debugPrint('GET /get-notes status: ${response.statusCode}');
    debugPrint('GET /get-notes data: ${response.data}');

    if (response.statusCode != 200) {
      throw Exception('Failed to load notes.');
    }

    final data = response.data;

    final List<dynamic> notesList =
    (data is Map<String, dynamic> && data['notes'] is List)
        ? data['notes']
        : <dynamic>[];

    final notes = notesList
        .map((m) => Note.fromMap(Map<String, dynamic>.from(m)))
        .toList();

    debugPrint('Parsed ${notes.length} notes from response');

    notes.sort((a, b) {
      final aTime =
          a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime =
          b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });

    return notes;
  }

  /// ================= CREATE NOTE =================
  Future<Note> createNote(String content) async {
    final response = await _dio.post(
      '/add-note',
      data: {'description': content},
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create note.');
    }

    final data = response.data;

    if (data is Map<String, dynamic>) {
      final noteJson =
      (data['note'] is Map) ? data['note'] : data['data'];
      if (noteJson is Map) {
        return Note.fromMap(Map<String, dynamic>.from(noteJson));
      }
    }

    return Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: content,
      ownerUsername: 'You',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// ================= UPDATE NOTE =================
  Future<Note> updateNote(String noteId, String content) async {
    final response = await _dio.put(
      '/update-note/$noteId',
      data: {'description': content},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update note.');
    }

    final data = response.data;

    if (data is Map<String, dynamic>) {
      if (data['note'] is Map) {
        return Note.fromMap(Map<String, dynamic>.from(data['note']));
      }
      if (data['data'] is Map) {
        return Note.fromMap(Map<String, dynamic>.from(data['data']));
      }
    }

    return Note(
      id: noteId,
      content: content,
      ownerUsername: 'You',
      updatedAt: DateTime.now(),
    );
  }

  /// ================= DELETE NOTE =================
  Future<void> deleteNote(String noteId) async {
    final response = await _dio.delete('/delete-note/$noteId');

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete note.');
    }
  }
}

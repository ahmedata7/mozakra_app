import 'package:flutter/material.dart';

import 'data/notes_local_storage.dart';
import 'models/note_item.dart';
import 'widgets/note_editor_sheet.dart';
import 'widgets/note_list_tile.dart';
import '../../services/user_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  static const int _maxNotes = 1000;

  final NotesLocalStorage _storage = NotesLocalStorage();
  List<NoteItem> _notes = const [];
  bool _isLoading = true;
  String _currentUserId = '';
  String _currentUserName = 'You';

  @override
  void initState() {
    super.initState();
    _load();
    _loadUserInfo();
  }

  Future<void> _load() async {
    final loaded = await _storage.loadNotes();
    if (!mounted) return;
    setState(() {
      _notes = loaded;
      _isLoading = false;
    });
  }

  Future<void> _loadUserInfo() async {
    try {
      final user = await UserService.getCurrentUser();
      if (mounted && user != null) {
        setState(() {
          _currentUserId = user.id;
          _currentUserName = user.name;
        });
      }
    } catch (e) {
      debugPrint('Error loading user info: $e');
    }
  }

  Future<void> _persist() async {
    await _storage.saveNotes(_notes);
  }

  Future<void> _addNote() async {
    if (_notes.length >= _maxNotes) {
      _showSnackBar('Maximum of $_maxNotes notes reached.');
      return;
    }

    final text = await _openEditor();
    if (text == null) return;

    final now = DateTime.now();
    final newNote = NoteItem(
      id: now.microsecondsSinceEpoch.toString(),
      text: text,
      createdAt: now,
      updatedAt: now,
    );

    setState(() {
      _notes = [newNote, ..._notes];
    });
    await _persist();
  }

  Future<void> _editNote(NoteItem note) async {
    final text = await _openEditor(initialText: note.text);
    if (text == null) return;

    final updated = note.copyWith(
      text: text,
      updatedAt: DateTime.now(),
    );

    setState(() {
      _notes = _notes.map((n) => n.id == note.id ? updated : n).toList();
    });
    await _persist();
  }

  Future<void> _deleteNote(String id) async {
    setState(() {
      _notes = _notes.where((n) => n.id != id).toList();
    });
    await _persist();
  }

  
  Future<String?> _openEditor({String? initialText}) async {
    return await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => NoteEditorSheet(initialText: initialText),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                const Text(
                  'Notes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Text(
                    '${_notes.length}/$_maxNotes',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 40,
                  width: 40,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _addNote,
                      child: const Icon(Icons.add, color: Colors.black87),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notes.isEmpty
                    ? _EmptyNotesState(onCreate: _addNote)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                        itemCount: _notes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final note = _notes[index];
                          return NoteListTile(
                            note: note,
                            onTap: () => _editNote(note),
                            onDelete: () => _deleteNote(note.id),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _EmptyNotesState extends StatelessWidget {
  final VoidCallback onCreate;

  const _EmptyNotesState({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.note_alt_outlined,
                size: 44,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No notes yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Create quick notes and keep them here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onCreate,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
              ),
              child: const Text('Create note'),
            ),
          ],
        ),
      ),
    );
  }
}

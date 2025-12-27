import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'models/note_model.dart';
import '../../services/notes_service.dart';
import 'widgets/note_list_tile.dart';
import 'widgets/note_editor_sheet.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  static const int _maxNotes = 1000;

  final NotesService _notesService = NotesService();
  List<Note> _notes = [];
  final Set<String> _pendingNoteIds = <String>{};
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final notes = await _notesService.getUserNotes();
      debugPrint('Loaded ${notes.length} notes from API');
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Failed to load notes: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }
  Future<void> _addNote() async {
    if (_notes.length >= _maxNotes) {
      _showSnackBar('Maximum of $_maxNotes notes reached.');
      return;
    }

    final text = await _openEditor();
    if (text == null || text.trim().isEmpty) return;

    try {
      debugPrint('Creating note...');
      await _notesService.createNote(text);

      if (!mounted) return;

      // 🔥 الحل الحقيقي
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      final notes = await _notesService.getUserNotes();

      if (!mounted) return;

      setState(() {
        _notes = notes;
        _isLoading = false;
      });

    } catch (e) {
      debugPrint('Failed to create note: $e');
      _showSnackBar('Failed to create note.');
    }
  }



  Future<void> _editNote(Note note) async {
    if (note.isSharedWithCurrentUser) {
      _showSnackBar('You can only edit your own notes.');
      return;
    }

    final text = await _openEditor(initialText: note.content);
    if (text == null) return;

    setState(() => _pendingNoteIds.add(note.id));

    try {
      final updated = await _notesService.updateNote(note.id, text);
      if (!mounted) return;
      setState(() {
        final index = _notes.indexWhere((n) => n.id == note.id);
        if (index != -1) {
          _notes[index] = updated;
        }
        _pendingNoteIds.remove(note.id);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _pendingNoteIds.remove(note.id));
      _showSnackBar('Failed to update note.');
    }
  }

  Future<bool> _deleteNote(Note note) async {
    if (note.isSharedWithCurrentUser) {
      _showSnackBar('You can only delete your own notes.');
      return false;
    }

    setState(() => _pendingNoteIds.add(note.id));

    try {
      await _notesService.deleteNote(note.id);
      if (!mounted) return false;
      setState(() {
        _notes.removeWhere((n) => n.id == note.id);
        _pendingNoteIds.remove(note.id);
      });
      return true;
    } catch (e) {
      if (!mounted) return false;
      setState(() => _pendingNoteIds.remove(note.id));
      _showSnackBar('Failed to delete note.');
      return false;
    }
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
                if (_hasError)
                  IconButton(
                    onPressed: _loadNotes,
                    icon: const Icon(Icons.refresh, color: Colors.white),
                  ),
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
                ? _buildLoadingState()
                    : _notes.isEmpty
                        ? _buildEmptyState()
                        : _buildNotesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.white.withValues(alpha: 0.3),
            highlightColor: Colors.white.withValues(alpha: 0.1),
            child: Container(
              width: double.infinity,
              height: 120,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Shimmer.fromColors(
            baseColor: Colors.white.withValues(alpha: 0.3),
            highlightColor: Colors.white.withValues(alpha: 0.1),
            child: Container(
              width: double.infinity,
              height: 120,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildEmptyState() {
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
              'Create quick notes and access them anywhere.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _addNote,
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

  Widget _buildNotesList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      itemCount: _notes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final note = _notes[index];
        final isPending = _pendingNoteIds.contains(note.id);

        return NoteListTile(
          note: note,
          isPending: isPending,
          onTap: () => _editNote(note),
          onDelete: () => _deleteNote(note),
        );
      },
    );
  }
}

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
  final List<Note> _pendingNotes = []; // For optimistic updates
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final notes = await _notesService.getUserNotes();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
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

    // Optimistic update
    final tempNote = Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text,
      ownerUsername: 'You',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() {
      _notes = [tempNote, ..._notes];
      _pendingNotes.add(tempNote);
    });

    try {
      final createdNote = await _notesService.createNote(text);
      
      // Replace temp note with real note
      setState(() {
        final index = _notes.indexWhere((note) => note.id == tempNote.id);
        if (index != -1) {
          _notes[index] = createdNote;
        }
        _pendingNotes.remove(tempNote);
      });
    } catch (e) {
      // Rollback optimistic update
      setState(() {
        _notes.remove(tempNote);
        _pendingNotes.remove(tempNote);
      });
      _showSnackBar('Failed to create note: ${e.toString()}');
    }
  }

  Future<void> _editNote(Note note) async {
    if (note.isSharedWithCurrentUser) {
      _showSnackBar('You can only edit your own notes.');
      return;
    }

    final text = await _openEditor(initialText: note.content);
    if (text == null || text.trim().isEmpty) return;

    final originalContent = note.content;
    
    // Optimistic update
    setState(() {
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _notes[index] = note.copyWith(content: text, updatedAt: DateTime.now());
      }
    });

    try {
      await _notesService.updateNote(note.id, text);
    } catch (e) {
      // Rollback optimistic update
      setState(() {
        final index = _notes.indexWhere((n) => n.id == note.id);
        if (index != -1) {
          _notes[index] = note.copyWith(content: originalContent);
        }
      });
      _showSnackBar('Failed to update note: ${e.toString()}');
    }
  }

  Future<void> _deleteNote(Note note) async {
    if (note.isSharedWithCurrentUser) {
      _showSnackBar('You can only delete your own notes.');
      return;
    }

    // Optimistic update
    final originalNotes = List<Note>.from(_notes);
    setState(() {
      _notes.removeWhere((n) => n.id == note.id);
    });

    try {
      await _notesService.deleteNote(note.id);
    } catch (e) {
      // Rollback optimistic update
      setState(() {
        _notes = originalNotes;
      });
      _showSnackBar('Failed to delete note: ${e.toString()}');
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
                if (_errorMessage != null)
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
                : _errorMessage != null
                    ? _buildErrorState()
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

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.error_outline,
                size: 44,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Error loading notes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _loadNotes,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black87,
              ),
              child: const Text('Try again'),
            ),
          ],
        ),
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
              'Create quick notes and share them with friends.',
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
        final isPending = _pendingNotes.contains(note);
        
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

import 'package:flutter/material.dart';

import '../models/note_model.dart';

class NoteListTile extends StatelessWidget {
  final Note note;
  final bool isPending;
  final VoidCallback onTap;
  final Future<bool> Function() onDelete;


  const NoteListTile({
    super.key,
    required this.note,
    this.isPending = false,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final updated = note.updatedAt != null 
        ? _formatDate(note.updatedAt!)
        : note.createdAt != null
            ? _formatDate(note.createdAt!)
            : 'Unknown date';
    final content = note.content.trim();
    return Opacity(
      opacity: isPending ? 0.6 : 1.0,
      child: Dismissible(
        key: ValueKey(note.id),
        direction: note.isOwnedByCurrentUser ? DismissDirection.endToStart : DismissDirection.none,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.delete_outline,
            color: Colors.white,
            size: 28,
          ),
        ),
        confirmDismiss: (_) async {
          if (!note.isOwnedByCurrentUser) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('You can only delete your own notes.')),
            );
            return false;
          }

          final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text('Delete note?'),
                    content: const Text('This action can\'t be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  );
                },
              ) ??
              false;

          if (!confirmed) return false;
          return await onDelete();
        },
        child: Material(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: note.isOwnedByCurrentUser ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    content.isNotEmpty ? content : '— No content —',
                    maxLines: 4,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: content.isNotEmpty
                          ? Colors.black.withValues(alpha: 0.87)
                          : Colors.black.withValues(alpha: 0.45),
                      height: 1.3,
                      fontStyle: content.isNotEmpty ? FontStyle.normal : FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (note.isSharedWithCurrentUser) ...[
                        Icon(
                          Icons.share_outlined,
                          size: 16,
                          color: Colors.blue.withValues(alpha: 0.7),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Shared by @${note.sharedByUsername}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ] else if (note.isOwnedByCurrentUser) ...[
                        Icon(
                          Icons.person_outline,
                          size: 16,
                          color: Colors.black.withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          note.ownerUsername,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Icon(
                        Icons.schedule,
                        size: 16,
                        color: Colors.black.withValues(alpha: 0.45),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        updated,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black.withValues(alpha: 0.55),
                        ),
                      ),
                      const Spacer(),
                      if (note.isOwnedByCurrentUser) ...[
                        if (isPending)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                            ),
                          )
                        else ...[
                          IconButton(
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: const Text('Delete note?'),
                                        content: const Text('This action can\'t be undone.'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(context, false),
                                            child: const Text('Cancel'),
                                          ),
                                          FilledButton(
                                            onPressed: () => Navigator.pop(context, true),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      );
                                    },
                                  ) ??
                                  false;

                              if (!confirmed) return;
                              final ok = await onDelete();
                              if (!context.mounted) return;
                              if (!ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Failed to delete note.')),
                                );
                              }
                            },
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.black.withValues(alpha: 0.55),
                            tooltip: 'Delete',
                            iconSize: 20,
                          ),
                        ],
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(dateTime.day)}/${two(dateTime.month)} ${two(dateTime.hour)}:${two(dateTime.minute)}';
  }
}

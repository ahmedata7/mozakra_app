class Note {
  final String id;
  final String content;
  final String ownerUsername;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isSharedWithCurrentUser;

  Note({
    required this.id,
    required this.content,
    required this.ownerUsername,
    this.createdAt,
    this.updatedAt,
    this.isSharedWithCurrentUser = false,
  });

  /// 👇 GETTERS المطلوبة للـ UI
  bool get isOwnedByCurrentUser => !isSharedWithCurrentUser;

  String? get sharedByUsername =>
      isSharedWithCurrentUser ? ownerUsername : null;

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['_id']?.toString() ?? '',
      content: map['description']?.toString()
          ?? map['note']?.toString()
          ?? map['text']?.toString()
          ?? '',
      ownerUsername: 'You',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'].toString())
          : null,
    );
  }

}


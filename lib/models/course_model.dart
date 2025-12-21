class CourseModel {
  final String id;
  final String courseName;
  final String description;
  final String pdfUrl;
  final String? createdAt;
  final String? youtubePlaylistUrl;
  final String? brief;

  CourseModel({
    required this.id,
    required this.courseName,
    required this.description,
    required this.pdfUrl,
    this.createdAt,
    this.youtubePlaylistUrl,
    this.brief,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['_id'] as String,
      courseName: json['courseName'] as String,
      description: json['description'] as String? ?? '',
      pdfUrl: json['pdfUrl'] as String,
      createdAt: json['createdAt'] as String?,
      youtubePlaylistUrl: json['youtubePlaylistUrl'] as String?,
      brief: json['brief'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'courseName': courseName,
      'description': description,
      'pdfUrl': pdfUrl,
      if (createdAt != null) 'createdAt': createdAt,
      if (youtubePlaylistUrl != null) 'youtubePlaylistUrl': youtubePlaylistUrl,
      if (brief != null) 'brief': brief,
    };
  }
}


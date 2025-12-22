class CourseModel {
  final String id;
  final String courseName;
  final String description;
  final String pdfUrl;
  final String createdAt;

  CourseModel({
    required this.id,
    required this.courseName,
    required this.description,
    required this.pdfUrl,
    this.createdAt = '',
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['_id'] as String,
      courseName: json['courseName'] as String,
      description: json['description'] as String? ?? '',
      pdfUrl: json['pdfUrl'] as String,
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'courseName': courseName,
      'description': description,
      'pdfUrl': pdfUrl,
      'createdAt': createdAt,
    };
  }
}



class SubjectModel {
  final String name;
  final String playlistUrl;

  const SubjectModel({
    required this.name,
    required this.playlistUrl,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      name: json['name'] as String,
      playlistUrl: json['playlistUrl'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'playlistUrl': playlistUrl,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SubjectModel &&
        other.name == name &&
        other.playlistUrl == playlistUrl;
  }

  @override
  int get hashCode => name.hashCode ^ playlistUrl.hashCode;

  @override
  String toString() => 'SubjectModel(name: $name, playlistUrl: $playlistUrl)';
}

class SubjectsData {
  static const List<SubjectModel> allSubjects = [
    SubjectModel(
      name: 'Calculus',
      playlistUrl: 'https://m.youtube.com/playlist?list=PLxIvc-MGOs6gkSl_PPAVJpebKDLo-ijEC',
    ),
    SubjectModel(
      name: 'Discrete Mathematics',
      playlistUrl: 'https://www.youtube.com/playlist?list=PLxIvc-MGOs6gZlMVYOOEtUHJmfUquCjwz',
    ),
    SubjectModel(
      name: 'Linear Algebra',
      playlistUrl: 'https://www.youtube.com/playlist?list=PLxIvc-MGOs6iQXFnjF_STbhGdrZBphrv_',
    ),
    SubjectModel(
      name: 'Statistics and Probability',
      playlistUrl: 'https://www.youtube.com/playlist?list=PLxIvc-MGOs6gW9SgkmoxE5w9vQkID1_r-',
    ),
    SubjectModel(
      name: 'Computer Programming',
      playlistUrl: 'https://www.youtube.com/playlist?list=PL0HDIDr4prB-vEUrRHwZ823CwNWYuxgkH',
    ),
    SubjectModel(
      name: 'Electronics',
      playlistUrl: 'https://www.youtube.com/playlist?list=PLMvCBYwRyglimF7LTRUUlO_vqgmmXuofN',
    ),
    SubjectModel(
      name: 'English',
      playlistUrl: 'https://www.youtube.com/watch?v=klGULy6aQvo&list=PLDbx2NJyVLXErN9ON91p5KzY8GhpPkrjX&index=1',
    ),
    SubjectModel(
      name: 'Introduction to information system',
      playlistUrl: 'https://www.youtube.com/playlist?list=PLCXxeGQt1gBxyEhnqcB19-bYNHVQAy5rZ',
    ),
    SubjectModel(
      name: 'Introduction to Computer science',
      playlistUrl: 'https://m.youtube.com/playlist?list=PLCXxeGQt1gBwdHRJ8fCjtqiwQbqytx0Cm',
    ),
    SubjectModel(
      name: 'Object Oriented Programming',
      playlistUrl: 'https://www.youtube.com/playlist?list=PLCXxeGQt1gBbydbFTSqD-ntSGzORa3je0t',
    ),
    SubjectModel(
      name: 'Operating Research',
      playlistUrl: 'https://www.youtube.com/playlist?list=PLCXxeGQt1gBwgIJm6VGCBYJ6BgLTtnTeg',
    ),
    SubjectModel(
      name: 'Physics',
      playlistUrl: 'https://www.youtube.com/playlist?list=PLCXxeGQt1gBx_DWGDSjPmrpWZrjZgrH9b',
    ),
    SubjectModel(
      name: 'Communication Skills',
      playlistUrl: 'https://m.youtube.com/playlist?list=PLCXxeGQt1gBxC1R4PskhUbHVlRBO8lgWh',
    ),
  ];
}

import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/content_screen/content_show_screen.dart';
import 'package:mozakra_app/models/subject_model.dart';
import 'package:url_launcher/url_launcher.dart';

class VideoCoursesScreen extends StatelessWidget {
  const VideoCoursesScreen({super.key});

  static const List<String> allSubjects = [
    'Calculus',
    'Discrete Mathematics',
    'Linear Algebra',
    'Statistics and Probability',
    'Computer Programming',
    'Electronics',
    'English',
    'Introduction to information system',
    'Introduction to Computer science',
    'Object Oriented Programming',
    'Operating Research',
    'Physics',
    'Communication Skills',
  ];

  String _playlistUrlForSubject(String subjectName) {
    final subjectIndex = allSubjects.indexOf(subjectName);
    if (subjectIndex != -1 && subjectIndex < SubjectsData.allSubjects.length) {
      return SubjectsData.allSubjects[subjectIndex].playlistUrl;
    }
    return 'https://www.youtube.com/playlist?list=PLACEHOLDER_${Uri.encodeComponent(subjectName)}';
  }

  Future<void> _launchPlaylist(String playlistUrl) async {
    final Uri url = Uri.parse(playlistUrl);
    
    try {
      if (!await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      )) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      debugPrint('Error launching playlist: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: allSubjects.length,
            itemBuilder: (context, index) {
              final subject = allSubjects[index];
              final playlistUrl = _playlistUrlForSubject(subject);

              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 4.0,
                  horizontal: 20.0,
                ),
                child: InkWell(
                  onTap: () {
                    final playlistUrl = _playlistUrlForSubject(subject);
                    _launchPlaylist(playlistUrl);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      alignment: Alignment.center,
                      height: 60,
                      width: double.infinity,
                      color: Colors.white54,
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          const Icon(
                            Icons.video_library_outlined,
                            color: Colors.black87,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              subject,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.chevron_right,
                            color: Colors.black54,
                          ),
                          const SizedBox(width: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

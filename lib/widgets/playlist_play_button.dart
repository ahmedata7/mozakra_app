import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/subject_model.dart';

class PlaylistPlayButton extends StatelessWidget {
  final SubjectModel subject;

  const PlaylistPlayButton({
    super.key,
    required this.subject,
  });

  Future<void> _launchPlaylist() async {
    final Uri url = Uri.parse(subject.playlistUrl);
    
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
    return ElevatedButton.icon(
      onPressed: _launchPlaylist,
      icon: const Icon(Icons.play_arrow),
      label: const Text('Play'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
    );
  }
}

class SubjectCard extends StatelessWidget {
  final SubjectModel subject;

  const SubjectCard({
    super.key,
    required this.subject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'YouTube Playlist',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            PlaylistPlayButton(subject: subject),
          ],
        ),
      ),
    );
  }
}

// Example usage in a screen:
class VideoCoursesExampleScreen extends StatelessWidget {
  const VideoCoursesExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Courses'),
        backgroundColor: Colors.blue,
      ),
      body: ListView.builder(
        itemCount: SubjectsData.allSubjects.length,
        itemBuilder: (context, index) {
          final subject = SubjectsData.allSubjects[index];
          return SubjectCard(subject: subject);
        },
      ),
    );
  }
}

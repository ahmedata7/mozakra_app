import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mozakra_app/ui_screens/account_icon_botton/account_icon_widget.dart';

class TracksCsScreen extends StatelessWidget {
  const TracksCsScreen({super.key});

  static const List<Map<String, String>> csTracks = [
    {
      'name': 'Computer Science',
      'url': 'https://roadmap.sh/computer-science',
      'icon': 'computer',
    },
    {
      'name': 'Software Engineering',
      'url': 'https://roadmap.sh/software-engineer',
      'icon': 'engineering',
    },
    {
      'name': 'Frontend Developer',
      'url': 'https://roadmap.sh/frontend',
      'icon': 'web',
    },
    {
      'name': 'Backend Developer',
      'url': 'https://roadmap.sh/backend',
      'icon': 'storage',
    },
    {
      'name': 'Mobile Developer (Flutter)',
      'url': 'https://roadmap.sh/flutter',
      'icon': 'phone_android',
    },
    {
      'name': 'Android Developer',
      'url': 'https://roadmap.sh/android',
      'icon': 'android',
    },
    {
      'name': 'iOS Developer',
      'url': 'https://roadmap.sh/ios',
      'icon': 'phone_iphone',
    },
    {
      'name': 'Data Scientist',
      'url': 'https://roadmap.sh/data-scientist',
      'icon': 'analytics',
    },
    {
      'name': 'AI / Machine Learning',
      'url': 'https://roadmap.sh/ai',
      'icon': 'psychology',
    },
    {
      'name': 'DevOps Engineer',
      'url': 'https://roadmap.sh/devops',
      'icon': 'cloud',
    },
    {
      'name': 'Cyber Security',
      'url': 'https://roadmap.sh/cyber-security',
      'icon': 'security',
    },
  ];

  Future<void> _launchRoadmap(String url) async {
    final Uri uri = Uri.parse(url);
    
    try {
      if (!await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      )) {
        throw Exception('Could not launch $url');
      }
    } catch (e) {
      debugPrint('Error launching roadmap: $e');
    }
  }

  IconData _getIconForTrack(String iconName) {
    switch (iconName) {
      case 'computer':
        return Icons.computer;
      case 'engineering':
        return Icons.build;
      case 'web':
        return Icons.web;
      case 'storage':
        return Icons.storage;
      case 'phone_android':
        return Icons.phone_android;
      case 'android':
        return Icons.android;
      case 'phone_iphone':
        return Icons.phone_iphone;
      case 'analytics':
        return Icons.analytics;
      case 'psychology':
        return Icons.psychology;
      case 'cloud':
        return Icons.cloud;
      case 'security':
        return Icons.security;
      default:
        return Icons.track_changes;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF5B8FD9),
              const Color(0xFF2E5C8A),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar with gradient background
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Expanded(
                      child: Text(
                        'CS Tracks',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const AccountIconWidget(),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Tracks List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  itemCount: csTracks.length,
                  itemBuilder: (context, index) {
                    final track = csTracks[index];
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: InkWell(
                        onTap: () => _launchRoadmap(track['url']!),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF5B8FD9).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    _getIconForTrack(track['icon']!),
                                    color: const Color(0xFF5B8FD9),
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        track['name']!,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF2E5C8A),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'View roadmap',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF5B8FD9).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward,
                                    color: Color(0xFF5B8FD9),
                                    size: 20,
                                  ),
                                ),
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
          ),
        ),
      ),
    );
  }
}
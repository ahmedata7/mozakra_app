import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ShowPdfScreen extends StatelessWidget {
  static const String routeName = "show-pdf-screen";

  final String pdfUrl;
  final String courseName;

  const ShowPdfScreen({
    super.key,
    required this.pdfUrl,
    required this.courseName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          courseName,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF5B8FD9),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: pdfUrl.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'PDF URL is not available',
                    style: TextStyle(fontSize: 18, color: Colors.red),
                  ),
                ],
              ),
            )
          : SfPdfViewer.network(
              pdfUrl,
              onDocumentLoadFailed: (details) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Failed to load PDF: ${details.description}',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              },
            ),
    );
  }
}

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:mozakra_app/services/cs_regulation_service.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class CsDepartmentRegulationScreen extends StatefulWidget {
  const CsDepartmentRegulationScreen({super.key});

  @override
  State<CsDepartmentRegulationScreen> createState() =>
      _CsDepartmentRegulationScreenState();
}

class _CsDepartmentRegulationScreenState
    extends State<CsDepartmentRegulationScreen> {
  late Future<Uint8List> _pdfFuture;

  @override
  void initState() {
    super.initState();
    _pdfFuture = CsRegulationService().fetchRegulationPdfBytes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CS Department Regulation'),
      ),
      body: FutureBuilder<Uint8List>(
        future: _pdfFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                textAlign: TextAlign.center,
              ),
            );
          }

          return SfPdfViewer.memory(snapshot.data!);
        },
      ),
    );
  }
}

// --- offences_screen.dart ---
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class OffencesScreen extends StatefulWidget {
  const OffencesScreen({super.key});

  @override
  State<OffencesScreen> createState() => _OffencesScreenState();
}

class _OffencesScreenState extends State<OffencesScreen> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Offenses & Fines"),
        backgroundColor: const Color(0xFF171476),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/user/home'),
        ),
      ),
      body: SfPdfViewer.asset('assets/offences.pdf', key: _pdfViewerKey),
    );
  }
}

// --- offences_screen.dart ---
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class Roadsigns extends StatefulWidget {
  const Roadsigns({super.key});

  @override
  State<Roadsigns> createState() => _RoadsignsState();
}

class _RoadsignsState extends State<Roadsigns> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Road Signs"),
        backgroundColor: const Color(0xFF171476),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/user/home'),
        ),
      ),
      body: SfPdfViewer.asset('assets/roadsigns.pdf', key: _pdfViewerKey),
    );
  }
}

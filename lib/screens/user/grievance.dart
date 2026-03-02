import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';

class GrievanceScreen extends StatefulWidget {
  const GrievanceScreen({super.key});

  @override
  State<GrievanceScreen> createState() => _GrievanceScreenState();
}

class _GrievanceScreenState extends State<GrievanceScreen> {
  final Uri grievanceLink = Uri.parse(
    "https://mahatrafficechallan.gov.in/MH-Echallan-Grievance/Grievance.htm;jsessionid=2606E320044D57B1C07CF9D5C76504E7?_qc=adf8207afb47b086412837182b9e0b41",
  );

  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _openGrievancePage();
  }

  Future<void> _openGrievancePage() async {
    final success = await launchUrl(
      grievanceLink,
      mode: LaunchMode.externalApplication,
    );

    if (!mounted) return;

    if (!success) {
      setState(() {
        hasError = true;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open grievance link.")),
      );
    } else {
      // keep loading a bit for UX consistency
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() => isLoading = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        context.go('/user/home'); // 👈 Always go back to home
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEFF6FC),
        appBar: AppBar(
          title: const Text(
            "Grievance",
            style: TextStyle(color: Colors.white), // ✅ White title
          ),
          backgroundColor: const Color(0xFF171476),
          iconTheme: const IconThemeData(color: Colors.white), // ✅ White arrow
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              context.go('/user/home'); // ✅ Back to home
            },
          ),
        ),
        body: Center(
          child: isLoading
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    CircularProgressIndicator(color: Color(0xFF171476)),
                    SizedBox(height: 16),
                    Text(
                      "Redirecting to Grievance Portal...",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )
              : hasError
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Failed to open grievance portal.",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF171476),
                        foregroundColor: Colors.white,
                      ),
                      label: const Text("Try Again"),
                      onPressed: _openGrievancePage,
                    ),
                  ],
                )
              : const Text(
                  "Website opened in browser.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
        ),
      ),
    );
  }
}

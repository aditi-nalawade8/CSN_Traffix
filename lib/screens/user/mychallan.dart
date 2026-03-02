import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';

class MyChallanScreen extends StatefulWidget {
  const MyChallanScreen({super.key});

  @override
  State<MyChallanScreen> createState() => _MyChallanScreenState();
}

class _MyChallanScreenState extends State<MyChallanScreen> {
  final Uri challanLink = Uri.parse(
    "https://mahatrafficechallan.gov.in/payechallan/mobileToLink.htm?_qc=954b728fdf604e742bb3857f79fee61d",
  );

  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _openChallanPage();
  }

  Future<void> _openChallanPage() async {
    final success = await launchUrl(
      challanLink,
      mode: LaunchMode.externalApplication,
    );

    if (!mounted) return;

    if (!success) {
      setState(() {
        hasError = true;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open challan link.")),
      );
    } else {
      // show loading for a short while, then mark as complete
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
        context.go('/user/home'); // 👈 Always go to home
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEFF6FC),
        appBar: AppBar(
          title: const Text(
            "My Challans",
            style: TextStyle(color: Colors.white), // ✅ White title
          ),
          backgroundColor: const Color(0xFF171476),
          iconTheme: const IconThemeData(
            color: Colors.white,
          ), // ✅ White back arrow
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              context.go('/user/home'); // ✅ Back goes to home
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
                      "Redirecting to Maharashtra Traffic Challan site...",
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
                      "Failed to open challan website.",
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
                      onPressed: _openChallanPage,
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

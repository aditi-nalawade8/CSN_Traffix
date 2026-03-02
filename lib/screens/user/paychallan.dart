import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class PayChallanScreen extends StatefulWidget {
  const PayChallanScreen({super.key});

  @override
  State<PayChallanScreen> createState() => _PayChallanScreenState();
}

class _PayChallanScreenState extends State<PayChallanScreen> {
  final Uri challanUrl = Uri.parse(
    "https://mahatrafficechallan.gov.in/payechallan/PaymentService.htm;jsessionid=3C2C81D4EEFD05EEF3D335438AD51DF2?_qc=a37e03830f70a6efc3354e94c7c952fb",
  );

  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _launchChallanUrl();
  }

  Future<void> _launchChallanUrl() async {
    final success = await launchUrl(
      challanUrl,
      mode: LaunchMode.externalApplication,
    );

    if (!mounted) return;

    if (!success) {
      setState(() {
        hasError = true;
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not open payment link. Please try again."),
        ),
      );
    } else {
      // keep showing "Loading" for UX consistency, then go silent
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
        context.go('/user/home'); // Always go home on back
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFEFF6FC),
        appBar: AppBar(
          title: const Text(
            "Pay E-Challan",
            style: TextStyle(color: Colors.white), // ✅ White title
          ),
          backgroundColor: const Color(0xFF171476),
          iconTheme: const IconThemeData(
            color: Colors.white,
          ), // ✅ White back arrow
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              context.go('/user/home'); // ✅ Go to home when back pressed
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
                      "Redirecting to Maharashtra Traffic E-Challan website...",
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
                      "Failed to open the website.",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.open_in_browser),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF171476),
                        foregroundColor: Colors.white,
                      ),
                      label: const Text("Try Again"),
                      onPressed: _launchChallanUrl,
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

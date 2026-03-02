import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

const kPrimary = Color(0xFF171476);
const kBackground = Color(0xFFEFF6FC);
const kCardBackground = Colors.white;
const kTextPrimary = Color(0xFF060606);

class CitizenServicesPage extends StatelessWidget {
  const CitizenServicesPage({Key? key}) : super(key: key);

  Future<void> _launchURL(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Could not open link")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Widget _buildServiceBox(
    BuildContext context,
    IconData icon,
    String title,
    String url,
    int index,
  ) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 80)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: InkWell(
        onTap: () => _launchURL(context, url),
        borderRadius: BorderRadius.circular(16),
        splashColor: kPrimary.withOpacity(0.2),
        highlightColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: kCardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.25),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: kPrimary,
                child: Icon(icon, size: 28, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kTextPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = [
      {
        "icon": Icons.assignment,
        "title": "Regular E-Complaint",
        "url": "https://citizen.mahapolice.gov.in/Citizen/MH/index.aspx",
      },
      {
        "icon": Icons.verified_user,
        "title": "Police Clearance",
        "url": "https://citizen.mahapolice.gov.in/Citizen/InvalidRequest.aspx",
      },
      {
        "icon": Icons.print,
        "title": "View / Print FIR",
        "url": "https://citizen.mahapolice.gov.in/Citizen/MH/index.aspx",
      },
      {
        "icon": Icons.people,
        "title": "Passport Verification",
        "url": "https://www.passportindia.gov.in/AppOnlineProject/welcomeLink",
      },
      {
        "icon": Icons.car_rental,
        "title": "E-Challan Details",
        "url": "https://echallan.parivahan.gov.in/",
      },
      {
        "icon": Icons.computer,
        "title": "Cyber E-Complaint",
        "url": "https://cybercrime.gov.in/",
      },
      {
        "icon": Icons.book,
        "title": "RTI",
        "url": "https://aurangabadcitypolice.gov.in/rti",
      },
      {
        "icon": Icons.assignment,
        "title": "Right to Service",
        "url": "https://aurangabadcitypolice.gov.in/rti",
      },
      {
        "icon": Icons.account_balance,
        "title": "Aaple Sarkar",
        "url": "https://aaplesarkar.mahaonline.gov.in/en",
      },
    ];

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text(
          "Citizen Services",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: kPrimary,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/user/home'),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // ✅ 2 boxes per row
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1, // ✅ keeps boxes square
            ),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final s = services[index];
              return _buildServiceBox(
                context,
                s["icon"] as IconData,
                s["title"] as String,
                s["url"] as String,
                index,
              );
            },
          ),
        ),
      ),
    );
  }
}

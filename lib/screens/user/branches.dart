import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

const kPrimary = Color(0xFF171476);
const kBackground = Color(0xFFEFF6FC);
const kCardBackground = Colors.white;
const kTextPrimary = Color(0xFF060606);

class BranchesScreen extends StatelessWidget {
  const BranchesScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    final branches = [
      {
        "icon": Icons.balance,
        "title": "Law and Order",
        "url": "https://aurangabadcitypolice.gov.in/law_order",
      },
      {
        "icon": Icons.traffic,
        "title": "Traffic Branch",
        "url": "https://aurangabadcitypolice.gov.in/traffic_wing",
      },
      {
        "icon": Icons.computer,
        "title": "Cyber Crime",
        "url": "https://aurangabadcitypolice.gov.in/cyber_crime",
      },
      {
        "icon": Icons.search,
        "title": "Crime Branch",
        "url": "https://aurangabadcitypolice.gov.in/crime_branch",
      },
      {
        "icon": Icons.group,
        "title": "Damini Patak",
        "url": "https://aurangabadcitypolice.gov.in/damini_patak",
      },
      {
        "icon": Icons.family_restroom,
        "title": "Bharosa Cell",
        "url": "https://aurangabadcitypolice.gov.in/bharosa_cell",
      },
      {
        "icon": Icons.admin_panel_settings,
        "title": "Special Branch",
        "url": "https://aurangabadcitypolice.gov.in/special_branch",
      },
      {
        "icon": Icons.balance_rounded,
        "title": "EOW",
        "url": "https://aurangabadcitypolice.gov.in/eow",
      },
      {
        "icon": Icons.shield,
        "title": "Other Wings",
        "url": "https://aurangabadcitypolice.gov.in",
      },
    ];

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kPrimary,
        title: const Text("Branches", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/user/home'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: GridView.builder(
          itemCount: branches.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final branch = branches[index];
            return _buildBranchCard(
              context,
              branch["icon"] as IconData,
              branch["title"] as String,
              branch["url"] as String,
              index,
            );
          },
        ),
      ),
    );
  }

  Widget _buildBranchCard(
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: kPrimary,
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

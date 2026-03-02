import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

const kBackground = Color(0xFFEFF6FC); // Light background
const kPrimary = Color(0xFF171476); // Dark Blue
const kTextPrimary = Color(0xFF060606);
const kTextSecondary = Color(0xFF555555);
const kCardBackground = Colors.white;

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  Future<void> _launch(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw "Could not launch $url";
    }
  }

  final List<Map<String, String>> officers = [
    {
      "name": "Shrimati. Nirmala Pardeshi",
      "rank": "Police Inspector",
      "officePhone": "0240-2240551",
      "mobile": "9226514024",
      "email": "ps.citychowk.abad@mahapolice.gov.in",
    },
    {
      "name": "Shree Sunil Mane",
      "rank": "Police Inspector",
      "officePhone": "0240-2240552",
      "mobile": "9226514025",
      "email": "ps.krantichowk.abad@mahapolice.gov.in",
    },
    {
      "name": "Shri. Mangesh Jagtap",
      "rank": "Police Inspector",
      "officePhone": "0240-2240562",
      "mobile": "9226514029",
      "email": "ps.begumpura.abad@mahapolice.gov.in",
    },
    {
      "name": "Smt. Pravina Yadav",
      "rank": "Police Inspector",
      "officePhone": "0240-2351333",
      "mobile": "9226514031",
      "email": "ps.vedantnagar.abad@mahapolice.gov.in",
    },
    {
      "name": "Shree Vivek Jadhav",
      "rank": "Assistant Police Inspector",
      "officePhone": "0240-2240554",
      "mobile": "9823225538",
      "email": "ps.cantt.abad@mahapolice.gov.in",
    },
    {
      "name": "Smt. Rekha Londhe",
      "rank": "Police Inspector",
      "officePhone": "0240-2615651",
      "mobile": "9226514030",
      "email": "psdaulatabad.abad@mahapolice.gov.in",
    },
    {
      "name": "Shree Rajendra Sahane",
      "rank": "Police Inspector",
      "officePhone": "0240-2240560",
      "mobile": "9921001474 / 9226514027",
      "email": "ps.waluj.abad@mahapolice.gov.in",
    },
    {
      "name": "Shree Rameshwar Gade",
      "rank": "Police Inspector",
      "officePhone": "0240-2240552",
      "mobile": "9226514028",
      "email": "ps.mwaluj.abad@mahapolice.gov.in",
    },
    {
      "name": "Shri. Shivaji Murlidhar Budhwant",
      "rank": "Police Inspector",
      "officePhone": "0240-2240555",
      "mobile": "9226514033",
      "email": "ps.jinsi.abad@mahapolice.gov.in",
    },
    {
      "name": "Shri. Somnath Jadhav",
      "rank": "Police Inspector",
      "officePhone": "0240-2240553",
      "mobile": "9226514032",
      "email": "ps.cidco.abad@mahapolice.gov.in",
    },
    {
      "name": "Shree Sachin Ingole",
      "rank": "Police Inspector",
      "officePhone": "0240-2240557",
      "mobile": "9226514036",
      "email": "ps.mwadi.abad@mahapolice.gov.in",
    },
    {
      "name": "Shree Gajanan Kalyankar",
      "rank": "Police Inspector",
      "officePhone": "0240-2240558",
      "mobile": "9881157978",
      "email": "ps.mcidco.abad@mahapolice.gov.in",
    },
    {
      "name": "Shrimati Sunita Misal",
      "rank": "Police Inspector",
      "officePhone": "0240-2981033",
      "mobile": "9226514039",
      "email": "psharsool.abad@mahapolice.gov.in",
    },
    {
      "name": "Shri. Sachin Kumbhar",
      "rank": "Police Inspector",
      "officePhone": "0240-2240556",
      "mobile": "99226514034",
      "email": "ps.jnagar.abad@mahapolice.gov.in",
    },
    {
      "name": "Shree Atul Yerme",
      "rank": "Police Inspector",
      "officePhone": "0240-2240561",
      "mobile": "9226514037",
      "email": "ps.osmanpura.abad@gmail.com",
    },
    {
      "name": "Shri. Krishna Shinde",
      "rank": "Police Inspector",
      "officePhone": "0240-2240565",
      "mobile": "9823416606",
      "email": "ps.satara.abad@mahapolice.gov.in",
    },
    {
      "name": "Shri. Ashok Bhandare",
      "rank": "Police Inspector",
      "officePhone": "0240-2484400",
      "mobile": "9892304867",
      "email": "pspundlik.abad@mahapolice.gov.in",
    },
    {
      "name": "Shree Shivcharan Pandhare",
      "rank": "Police Inspector",
      "officePhone": "0240-2326514",
      "mobile": "9226514017",
      "email": "picybercell.abad@mahapolice.gov.in",
    },
  ];

  int _selectedIndex = 2; // Contact tab selected

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);

    switch (index) {
      case 0:
        context.go('/user/home');
        break;
      case 1:
        context.go('/user/about');
        break;
      case 2:
        context.go('/user/contact');
        break;
      case 3:
        context.go('/user/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kPrimary,
        title: const Text("Contact Us", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: officers.length,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        itemBuilder: (context, index) {
          final officer = officers[index];

          return TweenAnimationBuilder(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(milliseconds: 400 + index * 70),
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 30 * (1 - value)),
                child: child,
              ),
            ),
            child: Card(
              color: kCardBackground, // ✅ White card
              margin: const EdgeInsets.symmetric(vertical: 8),
              elevation: 5,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      officer["name"]!,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: kPrimary,
                      ),
                    ),
                    Text(
                      officer["rank"]!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: kTextSecondary,
                      ),
                    ),
                    const Divider(
                      height: 20,
                      thickness: 1,
                      color: Color(0xFFE0E0E0),
                    ),

                    _buildContactRow(
                      icon: Icons.phone,
                      text: officer["officePhone"]!,
                      onTap: () => _launch("tel:${officer["officePhone"]}"),
                    ),
                    _buildContactRow(
                      icon: Icons.smartphone,
                      text: officer["mobile"]!,
                      onTap: () => _launch("tel:${officer["mobile"]}"),
                    ),
                    _buildContactRow(
                      icon: Icons.email,
                      text: officer["email"]!,
                      onTap: () => _launch("mailto:${officer["email"]}"),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: kCardBackground,
        currentIndex: _selectedIndex,
        selectedItemColor: kPrimary,
        unselectedItemColor: kTextSecondary,
        type: BottomNavigationBarType.fixed,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: "About"),
          BottomNavigationBarItem(
            icon: Icon(Icons.contact_page),
            label: "Contact",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Settings",
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, size: 18, color: kPrimary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 14, color: kTextPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

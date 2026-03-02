import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const kPrimary = Color(0xFF171476);
const kBackground = Color(0xFFEFF6FC);
const kTextPrimary = Color(0xFF060606);
const kTextSecondary = Color(0xFF555555);

class AboutUsPage extends StatefulWidget {
  const AboutUsPage({Key? key}) : super(key: key);

  @override
  State<AboutUsPage> createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;

  int _selectedIndex = 1; // About tab selected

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
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text("About Us", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        backgroundColor: kPrimary,
        automaticallyImplyLeading: false, // 🔹 Removes back button
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// 🔹 Top Banner Image with Fade-in
            FadeTransition(
              opacity: _fadeController,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                child: Image.asset(
                  "assets/images/office.jpeg",
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// 🔹 Title with Slide-in from top
            SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0, -0.5),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _slideController,
                      curve: Curves.easeOut,
                    ),
                  ),
              child: const Text(
                "FROM CP'S DESK",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kPrimary,
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// 🔹 Profile Image + Name + Designation with Fade
            FadeTransition(
              opacity: _fadeController,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 80,
                    backgroundImage: const AssetImage(
                      "assets/images/image.png",
                    ),
                    backgroundColor: Colors.grey[200],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Shri. Pravin Pawar (I.P.S)",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Commissioner of Police,\nChhatrapati Sambhajinagar, Maharashtra.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 🔹 Description with Smooth Fade + Slide from bottom
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 50.0, end: 0.0),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, value),
                  child: Opacity(opacity: (50 - value) / 50, child: child),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  "The Police Department is an indispensable organisation in modern society. "
                  "Over the years, the police have undergone a transition from only being an agency "
                  "of enforcement to an organisation offering service.\n\n"
                  "We are committed to ensuring the safety, security, and well-being of all citizens. "
                  "Our mission is to build trust with the public through transparency, efficiency, "
                  "and dedication towards justice.",
                  textAlign: TextAlign.justify,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: kTextPrimary,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),

      /// 🔹 Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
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
}

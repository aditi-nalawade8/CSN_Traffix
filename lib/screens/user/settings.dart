import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const kPrimary = Color(0xFF171476);
const kBackground = Color(0xFFEFF6FC);
const kTextPrimary = Color(0xFF060606);
const kTextSecondary = Color(0xFF555555);

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _selectedIndex = 3; // Settings tab selected

  String _selectedLanguage = "English"; // Default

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

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Choose Language"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLanguageOption("English"),
              _buildLanguageOption("Marathi"),
              _buildLanguageOption("Hindi"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close", style: TextStyle(color: kPrimary)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLanguageOption(String lang) {
    return RadioListTile<String>(
      activeColor: kPrimary,
      title: Text(lang, style: const TextStyle(color: kTextPrimary)),
      value: lang,
      groupValue: _selectedLanguage,
      onChanged: (value) {
        setState(() {
          _selectedLanguage = value!;
        });
        Navigator.pop(context); // Close dialog
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Language changed to $value")));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kPrimary,
        title: const Text("Settings", style: TextStyle(color: Colors.white)),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: const Icon(Icons.language, color: kPrimary),
            title: const Text(
              "Change Language",
              style: TextStyle(fontSize: 16, color: kTextPrimary),
            ),
            subtitle: Text(
              _selectedLanguage,
              style: const TextStyle(color: kTextSecondary),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: kTextSecondary,
            ),
            onTap: _showLanguageDialog,
          ),
        ),
      ),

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

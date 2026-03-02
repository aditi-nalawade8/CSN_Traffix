import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const kPrimary = Color(0xFF171476);
const kBackground = Color(0xFFEFF6FC);
const kTextPrimary = Color(0xFF060606);
const kTextSecondary = Color(0xFF555555);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsScreen> {
  String _selectedLanguage = "English"; // Default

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
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/admin/home'),
        ),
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
    );
  }
}

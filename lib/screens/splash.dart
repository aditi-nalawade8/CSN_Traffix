import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final supabase = Supabase.instance.client;
  final storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _handleNavigation();
  }

  Future<void> _handleNavigation() async {
    await Future.delayed(const Duration(seconds: 2)); // Optional splash delay

    try {
      if (supabase.auth.currentSession != null) {
        await supabase.auth.refreshSession();
      }
    } catch (_) {
      context.go('/role');
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      context.go('/role');
      return;
    }

    final uid = user.id;

    final person = await supabase
        .from('people')
        .select()
        .eq('pid', uid)
        .maybeSingle();

    if (person != null) {
      context.go('/user/home');
      return;
    }

    final admin = await supabase
        .from('admins')
        .select()
        .eq('aid', uid)
        .maybeSingle();

    if (admin != null) {
      context.go('/admin/home');
      return;
    }

    final role = await storage.read(key: 'selected_role');

    if (role == 'user') {
      context.go('/user/signup');
    } else {
      context.go('/role'); // fallback
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFEFF6FC),
      body: Center(
        child: SizedBox(
          height: 300, // Increased logo size
          width: 300,
          child: Image(
            image: AssetImage('assets/images/logo.png'), // your logo path
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

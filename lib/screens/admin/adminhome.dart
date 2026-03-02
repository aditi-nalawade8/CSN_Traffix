import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 🎨 Palette
const kBackground = Color(0xFFEFF6FC);
const kPrimary = Color(0xFF171476);
const kTextPrimary = Color(0xFF060606);
const kTextSecondary = Color(0xFF555555);
const kCardBackground = Color(0xFFFFFFFF);

class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
  final supabase = Supabase.instance.client;

  String greeting = '';

  @override
  void initState() {
    super.initState();
    _setGreeting();
  }

  /// 🕒 Correct Greeting
  void _setGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else if (hour < 21) {
      greeting = 'Good Evening';
    } else {
      greeting = 'Good Night';
    }
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (mounted) context.go('/role');
  }

  final List<_MenuItem> _menuItems = const [
    _MenuItem('Public Notices', Icons.warning_amber, '/admin/notices'),
    _MenuItem('Alert Traffic', Icons.notification_important, '/admin/alert'),
    _MenuItem('Incident', Icons.report_problem, '/admin/incidents'),
    _MenuItem('Report', Icons.insert_chart, '/admin/report'),
    _MenuItem('Settings', Icons.settings, '/admin/settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.08,
              child: Image.asset(
                'assets/images/logo.png',
                width: 400,
                height: 400,
              ),
            ),
          ),

          Column(
            children: [
              /// 🔝 Header
              Container(
                color: kPrimary,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                      child: const Text(
                        'A',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: kPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    /// 📝 Greeting + Fixed Name
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Hey Admin 👮‍♂️",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            greeting,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),

                    IconButton(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout, color: Colors.white),
                    ),
                  ],
                ),
              ),

              /// 🟦 Menu Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GridView.builder(
                    itemCount: _menuItems.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                    itemBuilder: (_, index) {
                      final item = _menuItems[index];
                      final disabled = item.disabled;

                      return GestureDetector(
                        onTap: disabled ? null : () => context.go(item.route),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: disabled
                                ? Colors.grey.shade200
                                : kCardBackground,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              if (!disabled)
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                            ],
                            border: Border.all(
                              color: disabled
                                  ? Colors.grey.shade400
                                  : kPrimary.withOpacity(0.2),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: disabled ? Colors.grey : kPrimary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 28,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                item.title,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: disabled ? Colors.grey : kTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final String route;
  final bool disabled;

  const _MenuItem(this.title, this.icon, this.route, {this.disabled = false});
}

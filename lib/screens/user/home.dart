// --- user_home_screen.dart ---
import 'package:csn_traffix/screens/user/notification_controller.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// 🎨 Palette
const kBackground = Color(0xFFEEEEEE);
const kPrimary = Color(0xFF171476);
const kTextPrimary = Color(0xFF060606);
const kTextSecondary = Color(0xFF555555);
const kCardBackground = Color(0xFFFFFFFF);

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key});

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  final supabase = Supabase.instance.client;

  String greeting = "";
  String userName = "User";

  int _currentIndex = 0;
  static bool _welcomeShown = false;

  /// Alert system
  int newAlertCount = 0;
  List<Map<String, dynamic>> alerts = [];
  late final RealtimeChannel _alertChannel;

  final List<_MenuItem> _menuItems = const [
    _MenuItem('Pay E-Challan', Icons.payment, '/user/pay-challan'),
    _MenuItem('My Challans', Icons.receipt, '/user/challans'),
    _MenuItem('Grievance', Icons.feedback, '/user/grievance'),
    _MenuItem('Public Notices', Icons.description, '/user/public-notices'),
    _MenuItem('Traffic Alerts', Icons.warning, '/alerts'),
    _MenuItem('Offenses & Fines', Icons.gavel, '/offenses'),
    _MenuItem('Road Signs', Icons.traffic, '/user/roadsigns'),
    _MenuItem('Know Your PS', Icons.quiz, '/user/ps'),
    _MenuItem('Branches', Icons.account_balance, '/user/branches'),
    _MenuItem(
      'Citizen Services',
      Icons.support_agent,
      '/user/citizen-services',
    ),
    _MenuItem(
      'Report Violation',
      Icons.camera_alt,
      '/civilian-report',
      isDisabled: true,
    ),
    _MenuItem('Tow Clamp', Icons.car_crash, '/user/tow', isDisabled: true),
  ];

  @override
  void initState() {
    super.initState();
    greeting = _getInstantGreeting();
    _loadUserName();
    _loadInitialAlerts();
    _subscribeAlertChannel();

    if (!_welcomeShown) {
      _welcomeShown = true;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _showWelcomePopup(context);
      });
    }
  }

  /// 🎉 Instant greeting — no loading
  String _getInstantGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    if (hour < 21) return "Good Evening";
    return "Good Night";
  }

  Future<void> _loadUserName() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final result = await supabase
        .from('people')
        .select('full_name')
        .eq('pid', user.id)
        .maybeSingle();

    final name = (result?['full_name'] as String?)?.trim();

    if (!mounted) return;

    setState(() {
      userName = (name != null && name.isNotEmpty) ? name : "User";
    });
  }

  /// Load alerts initially
  Future<void> _loadInitialAlerts() async {
    final result = await supabase
        .from('traffic_alerts')
        .select()
        .order('created_at', ascending: false);

    setState(() {
      alerts = List<Map<String, dynamic>>.from(result);
    });
  }

  /// LIVE alert subscription
  void _subscribeAlertChannel() {
    _alertChannel = supabase.channel('traffic-alerts-channel');

    _alertChannel.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'traffic_alerts',
      callback: (payload) {
        setState(() {
          newAlertCount++;
          alerts.insert(0, payload.newRecord);
        });
      },
    );

    _alertChannel.subscribe();
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (mounted) context.go('/role');
  }

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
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

  // ------------------------------------------------------------------
  // 🔔 POPUP NOTIFICATION LIST (THIS IS THE ONLY CHANGE YOU REQUESTED)
  // ------------------------------------------------------------------

  void _showNotificationPopup(List<AppNotification> list) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Notifications"),
        content: SizedBox(
          width: double.maxFinite,
          height: 350,
          child: list.isEmpty
              ? const Center(child: Text("No notifications"))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final n = list[i];
                    return ListTile(
                      title: Text(
                        n.title,
                        style: TextStyle(
                          fontWeight: n.isRead
                              ? FontWeight.normal
                              : FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(n.body),
                      trailing: n.isRead
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.mark_email_read),
                              onPressed: () => ref
                                  .read(notificationProvider.notifier)
                                  .markAsRead(n.id),
                            ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  /// 🔔 Notification Bell (UPDATED ONLY THIS)
  Widget _notificationBell() {
    return Consumer(
      builder: (context, ref, _) {
        final notifications = ref.watch(notificationProvider);

        return notifications.when(
          data: (list) {
            final unread = list.where((n) => !n.isRead).length;

            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications, color: Colors.white),
                  onPressed: () => _showNotificationPopup(list), // ⭐ Popup here
                ),
                if (unread > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
          loading: () => IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {},
          ),
          error: (e, st) => IconButton(
            icon: const Icon(Icons.notifications_off, color: Colors.white),
            onPressed: () {},
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // Welcome popup (unchanged)
  // --------------------------------------------------
  void _showWelcomePopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => ScaleTransitionDialog(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Welcome!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "We hope you have a safe and pleasant experience.",
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextSecondary),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Continue",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FC),

      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.08,
              child: Image.asset(
                'assets/images/logo.png',
                width: 400,
                height: 400,
                fit: BoxFit.contain,
              ),
            ),
          ),

          Column(
            children: [
              /// ===== HEADER =====
              Container(
                color: kPrimary,
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                      child: Text(
                        userName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: kPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Hey, $userName 👋",
                            style: const TextStyle(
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

                    _notificationBell(),

                    IconButton(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout, color: Colors.white),
                    ),
                  ],
                ),
              ),

              /// RED ALERT BAR
              Container(
                width: double.infinity,
                color: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: const Text(
                  "⚠️ Traffic Alert: Please follow the new rules in effect today!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              /// ========= GRID MENU =========
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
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
                      final disabled = item.isDisabled ?? false;

                      return GestureDetector(
                        onTap: disabled ? null : () => context.go(item.route),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: disabled
                                ? Colors.grey.shade300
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
                          padding: const EdgeInsets.all(16),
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

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: kCardBackground,
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        selectedItemColor: kPrimary,
        unselectedItemColor: kTextSecondary,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'About'),
          BottomNavigationBarItem(icon: Icon(Icons.phone), label: 'Contact'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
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
  final bool? isDisabled;
  const _MenuItem(this.title, this.icon, this.route, {this.isDisabled = false});
}

/// Popup animation wrapper
class ScaleTransitionDialog extends StatefulWidget {
  final Widget child;
  const ScaleTransitionDialog({super.key, required this.child});

  @override
  State<ScaleTransitionDialog> createState() => _ScaleTransitionDialogState();
}

class _ScaleTransitionDialogState extends State<ScaleTransitionDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: widget.child,
      ),
    );
  }
}

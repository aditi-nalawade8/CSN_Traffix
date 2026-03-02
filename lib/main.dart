import 'package:csn_traffix/screens/about.dart';
import 'package:csn_traffix/screens/admin/adminhome.dart';
import 'package:csn_traffix/screens/admin/adminlogin.dart';
import 'package:csn_traffix/screens/admin/incident.dart';
import 'package:csn_traffix/screens/admin/noticespublic.dart';
import 'package:csn_traffix/screens/admin/report.dart';
import 'package:csn_traffix/screens/admin/settings.dart';
import 'package:csn_traffix/screens/admin/traffic_alert.dart';
import 'package:csn_traffix/screens/roleselection.dart';
import 'package:csn_traffix/screens/splash.dart';
import 'package:csn_traffix/screens/user/alert.dart';
import 'package:csn_traffix/screens/user/branches.dart';
import 'package:csn_traffix/screens/user/citizen_services.dart';
import 'package:csn_traffix/screens/user/contactus.dart';
import 'package:csn_traffix/screens/user/grievance.dart';
import 'package:csn_traffix/screens/user/home.dart';
import 'package:csn_traffix/screens/user/knowps.dart';
import 'package:csn_traffix/screens/user/mychallan.dart';
import 'package:csn_traffix/screens/user/offenses.dart';
import 'package:csn_traffix/screens/user/paychallan.dart';
import 'package:csn_traffix/screens/user/publicnotices.dart';
import 'package:csn_traffix/screens/user/report/civillianreport.dart';
import 'package:csn_traffix/screens/user/report/incidenthistory.dart';
import 'package:csn_traffix/screens/user/report/incidentreport.dart';
import 'package:csn_traffix/screens/user/report/reportviolation.dart';
import 'package:csn_traffix/screens/user/report/violationhistory.dart';
import 'package:csn_traffix/screens/user/roadsigns.dart';
import 'package:csn_traffix/screens/user/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

// 👇 Screens (all your imports preserved)

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://jqyyjqjkapnszhpstvpa.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpxeXlqcWprYXBuc3pocHN0dnBhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTUwMDQwNDYsImV4cCI6MjA3MDU4MDA0Nn0.VFU3IUgmhQnKptNqZaJgqh1ycCUQQYJpdhBw6-YlE6U',
  );

  runApp(const ProviderScope(child: TrafficApp()));
}

class TrafficApp extends ConsumerWidget {
  const TrafficApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Traffic360',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      routerConfig: _router,
    );
  }
}

// 🔁 Routing (unchanged)
final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/role', builder: (_, __) => const RoleSelectionScreen()),

    // // 👤 User
    // GoRoute(path: '/user/tow', builder: (_, __) => const TowClampUserScreen()),
    // GoRoute(path: '/user/auth', builder: (_, __) => const AuthScreen()),
    // GoRoute(path: '/user/signup', builder: (_, __) => const UserSignupScreen()),
    GoRoute(path: '/user/home', builder: (_, __) => const UserHomeScreen()),
    GoRoute(path: '/user/contact', builder: (_, __) => ContactUsScreen()),
    GoRoute(
      path: '/user/challans',
      builder: (_, __) => const MyChallanScreen(),
    ),
    GoRoute(path: '/user/ps', builder: (_, __) => const ZoneScreen()),
    GoRoute(path: '/user/roadsigns', builder: (_, __) => Roadsigns()),
    GoRoute(
      path: '/user/pay-challan',
      builder: (_, __) => const PayChallanScreen(),
    ),
    GoRoute(path: '/user/about', builder: (_, __) => const AboutUsPage()),
    GoRoute(path: '/user/branches', builder: (_, __) => const BranchesScreen()),
    GoRoute(path: '/user/settings', builder: (_, __) => const SettingsPage()),
    GoRoute(
      path: '/civilian-report',
      builder: (_, __) => const CivilianReportMenu(),
    ),
    GoRoute(
      path: '/report-violation',
      builder: (_, __) => const ReportViolationDetailScreen(),
    ),
    GoRoute(
      path: '/violation-history',
      builder: (_, __) => const ViolationHistoryScreen(),
    ),
    GoRoute(
      path: '/report-incident',
      builder: (_, __) => const ReportIncidentScreen(),
    ),
    GoRoute(
      path: '/incident-history',
      builder: (_, __) => const IncidentHistoryScreen(),
    ),
    GoRoute(
      path: '/user/grievance',
      builder: (_, __) => const GrievanceScreen(),
    ),
    GoRoute(
      path: '/user/public-notices',
      builder: (_, __) => const PublicNoticeScreen(),
    ),
    GoRoute(
      path: '/user/citizen-services',
      builder: (_, __) => const CitizenServicesPage(),
    ),

    GoRoute(path: '/offenses', builder: (_, __) => const OffencesScreen()),
    GoRoute(path: '/alerts', builder: (_, __) => const TrafficAlertScreen()),

    // // 🛡️ Admin
    GoRoute(path: '/admin/login', builder: (_, __) => const AdminLoginScreen()),
    GoRoute(path: '/admin/home', builder: (_, __) => const AdminHomeScreen()),
    GoRoute(
      path: '/admin/notices',
      builder: (_, __) => const AdminNoticeScreen(),
    ),

    GoRoute(
      path: '/admin/alert',
      builder: (_, __) => const AdminTrafficAlertScreen(),
    ),
    GoRoute(
      path: '/admin/incidents',
      builder: (_, __) => const AdminIncidentScreen(),
    ),
    GoRoute(
      path: '/admin/report',
      builder: (_, __) => const AdminReportFoundScreen(),
    ),
    
    GoRoute(
      path: '/admin/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);

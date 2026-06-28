import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_page.dart';
import 'home_page.dart';
import 'my_packages_page.dart';
import 'contact_page.dart';
import 'profile_page.dart';
import 'features_page.dart';
import 'Tournament_Page.dart' show TournamentPage;
import 'edit_profile_page.dart';
import 'notifications_page.dart';
import 'privacy_page.dart';
import 'support_page.dart';
import 'live_stream_page.dart';
import 'tournament_registration_page.dart';

import 'contact_dashboard.dart';

import 'Admin_Pannal/admin_match_results_page.dart';
import 'Admin_Pannal/admin_tournament_registrations_page.dart';
import 'Admin_Pannal/create_tournament_page.dart';
import 'Admin_Pannal/tournament_management_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://fpehmnogcykwpiwzrvsx.supabase.co',
    anonKey: 'sb_publishable_DylnDFE7WxcsB4PMLehNiw_nzvp9nO6',
  );

  runApp(const GeneralEsportsApp());
}

class GeneralEsportsApp extends StatelessWidget {
  const GeneralEsportsApp({super.key});

  static const Color bg = Color(0xFFF0F8FF);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color accentRed = Color(0xFFFF2727);
  static const Color textDark = Color(0xFF112C70);
  static const Color textLight = Color(0xFF5F728B);
  static const Color white = Colors.white;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "General Esports",
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.light(
          primary: primaryBlue,
          secondary: accentRed,
          surface: white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          foregroundColor: textDark,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: primaryBlue,
          unselectedItemColor: textLight,
          selectedIconTheme: IconThemeData(
            color: primaryBlue,
            size: 26,
          ),
          unselectedIconTheme: IconThemeData(
            color: textLight,
            size: 24,
          ),
          showUnselectedLabels: true,
        ),
      ),
      initialRoute: "/login",
      routes: {
        "/login": (_) => const LoginPage(),
        "/app": (_) => const MainTabs(),
        "/package": (_) => const PackagePage(),
        "/features": (_) => const FeaturesPage(),
        "/edit-profile": (_) => const EditProfilePage(),
        "/notifications": (_) => const NotificationsPage(),
        "/privacy": (_) => const PrivacyPage(),
        "/support": (_) => const SupportPage(),
        "/live-stream": (_) => const LiveStreamPage(
              gameName: "Valorant",
              videoUrl: "https://www.youtube.com/watch?v=asxl9YbkDuw",
              isTournament: false,
            ),
        "/tournament-registration": (_) => const TournamentRegistrationPage(),

        "/admin": (_) => const TournamentManagementPage(),
        "/contact-dashboard": (_) => const ContactDashboardPage(),
        "/admin-match-results": (_) => const AdminMatchResultsPage(),
        "/admin-tournament-registrations": (_) =>
            const AdminTournamentRegistrationsPage(),
        "/create-tournament": (_) => const CreateTournamentPage(),
        "/tournament-management": (_) => const TournamentManagementPage(),
      },
    );
  }
}

class MainTabs extends StatefulWidget {
  final int initialIndex;

  const MainTabs({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  late int _index;

  final pages = const [
    HomePage(),
    PackagePage(),
    TournamentPage(),
    ContactPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 95,
        centerTitle: true,
        title: Image.asset(
          "assets/general_esports_logo_withname.png",
          height: 70,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Text(
              "GENERAL ESPORTS",
              style: TextStyle(
                color: GeneralEsportsApp.primaryBlue,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            );
          },
        ),
      ),
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) {
          setState(() {
            _index = i;
          });
        },
        selectedItemColor: GeneralEsportsApp.primaryBlue,
        unselectedItemColor: GeneralEsportsApp.textLight,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: "Store",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: "Tournament",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.support_agent),
            label: "Contact",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
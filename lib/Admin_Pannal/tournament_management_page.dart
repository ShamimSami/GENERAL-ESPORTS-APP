import 'package:flutter/material.dart';

import 'create_tournament_page.dart';
import 'admin_tournament_registrations_page.dart';
import 'admin_match_results_page.dart';
import 'admin_schedule_setup_page.dart';

class TournamentManagementPage extends StatelessWidget {
  const TournamentManagementPage({super.key});

  static const Color bg = Color(0xFFF3F6FA);
  static const Color textDark = Color(0xFF112C70);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: textDark),
        title: const Text(
          "Tournament Management",
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.95,
          children: [
            _card(
              context,
              Icons.add_circle,
              "Create Tournament",
              Colors.blue,
              const CreateTournamentPage(),
            ),
            _card(
              context,
              Icons.schedule,
              "Schedule Setup",
              Colors.orange,
              const AdminScheduleSetupPage(),
            ),
            _card(
              context,
              Icons.people,
              "Registrations",
              Colors.green,
              const AdminTournamentRegistrationsPage(),
            ),
            _card(
              context,
              Icons.workspace_premium,
              "Match Results",
              Colors.red,
              const AdminMatchResultsPage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    Widget targetPage,
  ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 2,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => targetPage),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: textDark.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
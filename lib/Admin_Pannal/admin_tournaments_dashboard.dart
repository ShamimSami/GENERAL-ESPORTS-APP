import 'package:flutter/material.dart';
import 'create_tournament_page.dart';
import 'admin_tournament_registrations_page.dart';
import 'admin_match_results_page.dart';

class AdminTournamentsDashboard extends StatelessWidget {
  const AdminTournamentsDashboard({super.key});

  static const Color bg = Color(0xFFF3F6FA);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color textDark = Color(0xFF112C70);
  static const Color textLight = Color(0xFF5F728B);

  @override
  Widget build(BuildContext context) {
    // Definitive list routing to your 5 new tournament features
    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Create Tournament',
        'subtitle': 'Setup and deploy new esports brackets',
        'icon': Icons.add_circle_outline_rounded,
        'page': const CreateTournamentPage(),
      },
      {
        'title': 'Tournament Registrations',
        'subtitle': 'Review roster submissions and player list',
        'icon': Icons.assignment_turned_in_rounded,
        'page': const AdminTournamentRegistrationsPage(),
      },
      
      {
        'title': 'Update Match Results',
        'subtitle': 'Input final scores and close matches',
        'icon': Icons.emoji_events_rounded,
        'page': const AdminMatchResultsPage(),
      },
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text(
          "Tournament Management",
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: textDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        itemCount: menuItems.length,
        separatorBuilder: (context, index) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final item = menuItems[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => item['page']),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      item['icon'],
                      color: primaryBlue,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'],
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: textDark,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['subtitle'],
                          style: const TextStyle(
                            color: textLight,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: textLight,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

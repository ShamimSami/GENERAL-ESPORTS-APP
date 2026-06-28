import 'package:flutter/material.dart';
import 'Tournament_live_stream_page.dart';
class TournamentPage extends StatelessWidget {
  const TournamentPage({super.key});

  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color accentRed = Color(0xFFFF2727);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textLight = Color(0xFF64748B);

  static const List<Map<String, dynamic>> tournaments = [
    {
      "id": "free_fire_t1",
      "name": "Free Fire",
      "image": "assets/Game_icons/freefire.jpg",
      "icon": Icons.local_fire_department,
      "video": "https://www.youtube.com/watch?v=SQklZaM5KGA",
    },
    {
      "id": "pubg_m_t1",
      "name": "PUBG Mobile",
      "image": "assets/Game_icons/pubg.jpg",
      "icon": Icons.sports_esports,
      "video": "https://www.youtube.com/watch?v=dla6rgVZ9zk",
    },
    {
      "id": "mobile_l_t1",
      "name": "Mobile Legends",
      "image": "assets/Game_icons/mobile_legends.png",
      "icon": Icons.emoji_events,
      "video": "https://www.youtube.com/watch?v=bj4xspZwQhk",
    },
    {
      "id": "fc_m_t1",
      "name": "FC Mobile",
      "image": "assets/Game_icons/fc_mobile.png",
      "icon": Icons.sports_soccer,
      "video": "https://www.youtube.com/watch?v=16Eqf3rkxZc",
    },
    {
      "id": "val_t1",
      "name": "Valorant",
      "image": "assets/Game_icons/Valorant_Logo.png",
      "icon": Icons.flash_on,
      "video": "https://www.youtube.com/watch?v=MXvyAVsnqTc",
    },
    {
      "id": "cod_m_t1",
      "name": "Call Of Duty Mobile",
      "image": "assets/Game_icons/Call_of_duty.jpeg",
      "icon": Icons.gps_fixed,
      "video": "https://www.youtube.com/watch?v=6dRAq9_yjbQ",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: primaryBlue,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "GENERAL ESPORTS\nTOURNAMENTS",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    "Join tournaments, watch streams and chat live.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: accentRed,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Text(
                      "LIVE NOW",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                itemCount: tournaments.length,
                itemBuilder: (context, index) {
                  final tournament = tournaments[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(26),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LiveStreamPage(
                                gameName: tournament["name"] as String,
                                videoUrl: tournament["video"] as String,
                                isTournament: true,
                                tournamentId: tournament["id"] as String,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            children: [
                              Container(
                                height: 58,
                                width: 58,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: primaryBlue.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.asset(
                                    tournament["image"] as String,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) {
                                      return Icon(
                                        tournament["icon"] as IconData,
                                        color: primaryBlue,
                                        size: 28,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tournament["name"] as String,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    const Text(
                                      "Tap to watch stream & view tournament",
                                      style: TextStyle(
                                        color: textLight,
                                        fontSize: 14,
                                        height: 1.4,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: textLight,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accentRed,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: const Icon(Icons.add, size: 28),
        label: const Text(
          "Register",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        onPressed: () {
          Navigator.pushNamed(context, "/tournament-registration");
        },
      ),
    );
  }
}
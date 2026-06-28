import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TournamentSchedulePage extends StatefulWidget {
  final String gameName;

  const TournamentSchedulePage({super.key, required this.gameName});

  @override
  State<TournamentSchedulePage> createState() => _TournamentSchedulePageState();
}

class _TournamentSchedulePageState extends State<TournamentSchedulePage> {
  final supabase = Supabase.instance.client;

  bool loading = true;

  Map<String, dynamic>? tournament;
  List<Map<String, dynamic>> registeredTeams = [];

  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color accentRed = Color(0xFFFF2727);
  static const Color darkSlate = Color(0xFF0F172A);
  static const Color textLight = Color(0xFF64748B);
  static const Color bgGrey = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    loadTournamentSchedule();
  }

  Future<void> loadTournamentSchedule() async {
    try {
      setState(() => loading = true);

      final data = await supabase
          .from("tournaments")
          .select()
          .order("id", ascending: false);

      final allTournaments = List<Map<String, dynamic>>.from(data);

      final activeTournaments = allTournaments.where((item) {
        final status = item["status"]?.toString().toLowerCase().trim();
        return status == "active" || status == "running";
      }).toList();

      final selected = activeTournaments.where((item) {
        final dbGame = item["game_name"]?.toString().toLowerCase().trim() ?? "";
        final pageGame = widget.gameName.toLowerCase().trim();

        return dbGame.contains(pageGame) || pageGame.contains(dbGame);
      }).toList();

      final selectedTournament = selected.isNotEmpty
          ? selected.first
          : activeTournaments.isNotEmpty
              ? activeTournaments.first
              : null;

      List<Map<String, dynamic>> teams = [];

      if (selectedTournament != null) {
        final teamData = await supabase
            .from("tournament_registrations")
            .select("team_name, full_name")
            .eq("tournament_id", selectedTournament["id"])
            .order("id", ascending: true);

        teams = List<Map<String, dynamic>>.from(teamData);
      }

      if (!mounted) return;

      setState(() {
        tournament = selectedTournament;
        registeredTeams = teams;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: accentRed,
          content: Text("Schedule load failed: $e"),
        ),
      );
    }
  }

  String? getGameImage(dynamic gameName, dynamic tournamentName) {
    final text =
        "${gameName ?? ""} ${tournamentName ?? ""}".toLowerCase().trim();

    if (text.contains("free fire") ||
        text.contains("freefire") ||
        text.contains("ff")) {
      return "assets/Game_icons/freefire.jpg";
    }

    if (text.contains("pubg") || text.contains("bgmi")) {
      return "assets/Game_icons/pubg.jpg";
    }

    if (text.contains("mobile legends") ||
        text.contains("mobile legend") ||
        text.contains("mlbb") ||
        text.contains("ml")) {
      return "assets/Game_icons/mobile_legends.png";
    }

    if (text.contains("valorant") || text.contains("val")) {
      return "assets/Game_icons/Valorant_Logo.png";
    }

    if (text.contains("fc mobile") || text.contains("fc")) {
      return "assets/Game_icons/fc_mobile.png";
    }

    if (text.contains("fifa")) {
      return "assets/Game_icons/fifa_2026.png";
    }

    if (text.contains("cod") ||
        text.contains("call of duty") ||
        text.contains("codm")) {
      return "assets/Game_icons/Call_of_duty.jpeg";
    }

    if (text.contains("efootball") ||
        text.contains("e football") ||
        text.contains("football")) {
      return "assets/Game_icons/efootball.png";
    }

    return null;
  }

  String formatDate(dynamic dateValue) {
    if (dateValue == null) return "Not Set";

    final date = DateTime.tryParse(dateValue.toString());
    if (date == null) return "Not Set";

    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];

    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  List<String> scheduleLines() {
    final details = tournament?["schedule_details"]?.toString().trim();

    if (details == null || details.isEmpty) {
      return [
        "Schedule details not added yet",
      ];
    }

    return details
        .split("\n")
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final titleGame = tournament?["game_name"] ?? widget.gameName;

    return Scaffold(
      backgroundColor: bgGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: darkSlate),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "$titleGame Schedule",
          style: const TextStyle(
            color: darkSlate,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : tournament == null
              ? const Center(
                  child: Text(
                    "No active tournament schedule found",
                    style: TextStyle(
                      color: darkSlate,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadTournamentSchedule,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBanner(),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader(
                                "Tournament Information",
                                Icons.info_outline,
                              ),
                              _buildInfoCard(
                                child: Column(
                                  children: [
                                    _buildScheduleRow(
                                      Icons.calendar_month,
                                      "Start Date",
                                      formatDate(tournament?["start_date"]),
                                    ),
                                    const Divider(height: 24),
                                    _buildScheduleRow(
                                      Icons.access_time_filled,
                                      "Match Timing",
                                      tournament?["match_time"]
                                                  ?.toString()
                                                  .trim()
                                                  .isNotEmpty ==
                                              true
                                          ? tournament!["match_time"].toString()
                                          : "Not Set",
                                    ),
                                    const Divider(height: 24),
                                    _buildScheduleRow(
                                      Icons.emoji_events,
                                      "Tournament Stage",
                                      tournament?["tournament_stage"]
                                                  ?.toString()
                                                  .trim()
                                                  .isNotEmpty ==
                                              true
                                          ? tournament!["tournament_stage"]
                                              .toString()
                                          : "Not Set",
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildSectionHeader(
                                "Official Map Rotation",
                                Icons.map_outlined,
                              ),
                              const SizedBox(height: 12),
                              _buildMapList(),
                              const SizedBox(height: 24),
                              _buildSectionHeader(
                                "Participating Teams",
                                Icons.groups_outlined,
                              ),
                              const SizedBox(height: 12),
                              _buildTeamsList(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildBanner() {
    final imageUrl = tournament?["schedule_image_url"]?.toString().trim();
    final game = tournament?["game_name"];
    final name = tournament?["name"];
    final assetImage = getGameImage(game, name);

    Widget imageWidget;

    if (imageUrl != null && imageUrl.startsWith("http")) {
      imageWidget = Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _fallbackBanner(assetImage);
        },
      );
    } else {
      imageWidget = _fallbackBanner(assetImage);
    }

    return SizedBox(
      width: double.infinity,
      height: 210,
      child: Stack(
        fit: StackFit.expand,
        children: [
          imageWidget,
          Container(color: Colors.black.withOpacity(0.40)),
          Positioned(
            left: 18,
            bottom: 18,
            right: 18,
            child: Text(
              tournament?["name"]?.toString() ?? "Tournament Schedule",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 24,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackBanner(String? assetImage) {
    if (assetImage == null) {
      return Container(color: darkSlate);
    }

    return Image.asset(
      assetImage,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(color: darkSlate);
      },
    );
  }

  Widget _buildMapList() {
    final lines = scheduleLines();

    return ListView.separated(
      itemCount: lines.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        return _buildMapCard(lines[index], "Match ${index + 1}");
      },
    );
  }

  Widget _buildTeamsList() {
    if (registeredTeams.isEmpty) {
      return _buildInfoCard(
        child: const Text(
          "No team registered yet.",
          style: TextStyle(
            color: textLight,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: registeredTeams.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final team = registeredTeams[index];

        final teamName = team["team_name"]?.toString().trim().isNotEmpty == true
            ? team["team_name"].toString()
            : "Solo Player";

        final playerName =
            team["full_name"]?.toString().trim().isNotEmpty == true
                ? team["full_name"].toString()
                : "Player";

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: primaryBlue.withOpacity(0.1),
              child: Text(
                "T${index + 1}",
                style: const TextStyle(
                  color: primaryBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              teamName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: darkSlate,
              ),
            ),
            subtitle: Text("Registered by: $playerName"),
            trailing: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 20,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primaryBlue, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: darkSlate,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: child,
    );
  }

  Widget _buildScheduleRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: bgGrey,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: textLight, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: textLight, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: darkSlate,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapCard(String mapName, String matchOrder) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.layers, color: accentRed, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              mapName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: darkSlate,
              ),
            ),
          ),
          Text(
            matchOrder,
            style: const TextStyle(
              color: textLight,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
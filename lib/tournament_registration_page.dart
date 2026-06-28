import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TournamentRegistrationPage extends StatefulWidget {
  const TournamentRegistrationPage({super.key});

  @override
  State<TournamentRegistrationPage> createState() =>
      _TournamentRegistrationPageState();
}

class _TournamentRegistrationPageState
    extends State<TournamentRegistrationPage> {
  final supabase = Supabase.instance.client;

  bool isLoading = false;
  bool loadingTournaments = true;

  List<Map<String, dynamic>> runningTournaments = [];
  Map<String, dynamic>? selectedTournament;

  final fullNameController = TextEditingController();
  final teamNameController = TextEditingController();
  final roleController = TextEditingController(text: "Player");
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  static const Color bg = Color(0xFFF3F6FA);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color accent = Color(0xFFFF2727);
  static const Color textDark = Color(0xFF112C70);
  static const Color textLight = Color(0xFF5F728B);

  @override
  void initState() {
    super.initState();
    loadRunningTournaments();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    teamNameController.dispose();
    roleController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> loadRunningTournaments() async {
    try {
      if (mounted) {
        setState(() => loadingTournaments = true);
      }

      final data = await supabase
          .from("tournaments")
          .select()
          .order("id", ascending: false);

      final allTournaments = List<Map<String, dynamic>>.from(data);

      final filteredTournaments = allTournaments.where((tournament) {
        final status = tournament["status"]?.toString().toLowerCase().trim();
        return status == "active" || status == "running";
      }).toList();

      if (!mounted) return;

      setState(() {
        runningTournaments = filteredTournaments;
        loadingTournaments = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loadingTournaments = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: accent,
          content: Text("Tournament load failed: $e"),
        ),
      );
    }
  }

  Future<void> registerTournament() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    if (selectedTournament == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a tournament")),
      );
      return;
    }

    if (fullNameController.text.trim().isEmpty ||
        teamNameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await supabase.from("tournament_registrations").insert({
        "user_id": user.id,
        "tournament_id": selectedTournament!["id"],
        "full_name": fullNameController.text.trim(),
        "team_name": teamNameController.text.trim(),
        "game_name": selectedTournament!["game_name"],
        "player_role": roleController.text.trim(),
        "phone": phoneController.text.trim(),
        "email": emailController.text.trim(),
      });

      fullNameController.clear();
      teamNameController.clear();
      phoneController.clear();
      emailController.clear();

      setState(() {
        selectedTournament = null;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Tournament Registration Successful"),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: accent,
          content: Text("Registration failed: $e"),
        ),
      );
    }

    if (mounted) setState(() => isLoading = false);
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

  Widget gameImageBox({
    required dynamic gameName,
    required dynamic tournamentName,
    double size = 48,
  }) {
    final imagePath = getGameImage(gameName, tournamentName);

    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEFF),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: imagePath == null
          ? const Icon(
              Icons.emoji_events_rounded,
              color: primaryBlue,
            )
          : Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.emoji_events_rounded,
                  color: primaryBlue,
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardBottom = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: textDark),
        title: const Text(
          "Tournament Registration",
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: textDark,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadRunningTournaments,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(16, 12, 16, keyboardBottom + 24),
            child: Column(
              children: [
                if (keyboardBottom == 0) _header(),
                if (keyboardBottom == 0) const SizedBox(height: 18),
                _formCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF001B7A), Color(0xFF0034E6)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "JOIN\nTOURNAMENT",
            style: TextStyle(
              fontSize: 28,
              height: 1,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 12),
          Text(
            "Select a running tournament and register your esports team.",
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _formCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _tournamentSelector(),
          const SizedBox(height: 12),
          _inputField("Full Name", fullNameController),
          const SizedBox(height: 12),
          _inputField("Team Name", teamNameController),
          const SizedBox(height: 12),
          _inputField(
            "Phone Number",
            phoneController,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          _inputField(
            "Email Address",
            emailController,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : registerTournament,
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.sports_esports),
              label: Text(
                isLoading ? "REGISTERING..." : "REGISTER NOW",
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tournamentSelector() {
    if (loadingTournaments) {
      return _infoBox("Loading running tournaments...", loading: true);
    }

    if (runningTournaments.isEmpty) {
      return _infoBox("No running tournament available right now.");
    }

    if (selectedTournament == null) {
      return InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _showTournamentBottomSheet,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              Icon(Icons.emoji_events_rounded, color: primaryBlue),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Select Running Tournament",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, color: textDark),
            ],
          ),
        ),
      );
    }

    final name = selectedTournament!["name"] ?? "Tournament";
    final gameName = selectedTournament!["game_name"] ?? "Game";
    final status = selectedTournament!["status"] ?? "active";

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: _showTournamentBottomSheet,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: primaryBlue.withOpacity(0.20),
          ),
        ),
        child: Row(
          children: [
            gameImageBox(
              gameName: gameName,
              tournamentName: name,
              size: 54,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$name",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$gameName • $status",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textLight,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, color: textDark),
          ],
        ),
      ),
    );
  }

  void _showTournamentBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.72,
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              children: [
                Container(
                  height: 5,
                  width: 44,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "SELECT RUNNING TOURNAMENT",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: runningTournaments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final tournament = runningTournaments[index];

                      final name = tournament["name"] ?? "Tournament";
                      final game = tournament["game_name"] ?? "Game";
                      final status = tournament["status"] ?? "active";

                      final isSelected =
                          selectedTournament?["id"] == tournament["id"];

                      return InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          setState(() {
                            selectedTournament = tournament;
                          });
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryBlue.withOpacity(0.08)
                                : bg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? primaryBlue
                                  : Colors.transparent,
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            children: [
                              gameImageBox(
                                gameName: game,
                                tournamentName: name,
                                size: 56,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "$name",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      "$game • $status",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: textLight,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: primaryBlue,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoBox(String text, {bool loading = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: loading ? bg : const Color(0xFFFFEFEF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          if (loading) ...[
            const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: loading ? textDark : accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputField(
    String hint,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: _fieldDecoration(hint),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }
}
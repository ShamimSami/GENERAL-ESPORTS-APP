import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminTournamentRegistrationsPage extends StatefulWidget {
  const AdminTournamentRegistrationsPage({super.key});

  @override
  State<AdminTournamentRegistrationsPage> createState() =>
      _AdminTournamentRegistrationsPageState();
}

class _AdminTournamentRegistrationsPageState
    extends State<AdminTournamentRegistrationsPage> {
  final supabase = Supabase.instance.client;

  bool loading = true;
  List<Map<String, dynamic>> registrations = [];

  static const Color bg = Color(0xFFF3F6FA);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color textDark = Color(0xFF112C70);
  static const Color textLight = Color(0xFF5F728B);

  @override
  void initState() {
    super.initState();
    loadRegistrations();
  }

  Future<void> loadRegistrations() async {
    try {
      final data = await supabase
          .from('tournament_registrations')
          .select()
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          registrations = List<Map<String, dynamic>>.from(data);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> refreshPage() async {
    setState(() {
      loading = true;
    });
    await loadRegistrations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Tournament Registrations",
          style: TextStyle(color: textDark, fontWeight: FontWeight.w900),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: refreshPage,
              child: registrations.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 250),
                        Center(
                            child: Text("No registrations found",
                                style: TextStyle(color: textLight))),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: registrations.length,
                      itemBuilder: (context, index) {
                        final item = registrations[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(20),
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: primaryBlue.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.emoji_events,
                                        color: primaryBlue),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      item['tournament_name'] ??
                                          "Unknown Tournament",
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w900,
                                          color: textDark),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24, thickness: 1),
                              _infoRow("Player", item['full_name'] ?? ''),
                              _infoRow("Team", item['team_name'] ?? 'N/A'),
                              _infoRow("Role", item['player_role'] ?? 'N/A'),
                              _infoRow("Phone", item['phone'] ?? ''),
                              _infoRow("Email", item['email'] ?? ''),
                              _infoRow("Type", item['registration_type'] ?? ''),
                            ],
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              "$title:",
              style:
                  const TextStyle(fontWeight: FontWeight.w700, color: textDark),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: textLight),
            ),
          ),
        ],
      ),
    );
  }
}

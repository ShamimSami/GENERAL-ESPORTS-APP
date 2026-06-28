import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminMatchResultsPage extends StatefulWidget {
  const AdminMatchResultsPage({super.key});

  @override
  State<AdminMatchResultsPage> createState() => _AdminMatchResultsPageState();
}

class _AdminMatchResultsPageState extends State<AdminMatchResultsPage> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> tournaments = [];
  List<Map<String, dynamic>> matches = [];
  int? selectedTournamentId;
  bool loading = true;

  static const Color bg = Color(0xFFF3F6FA);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color textDark = Color(0xFF112C70);

  @override
  void initState() {
    super.initState();
    loadTournaments();
  }

  Future<void> loadTournaments() async {
    try {
      final data =
          await supabase.from('tournaments').select().order('created_at');
      if (mounted) {
        setState(() {
          tournaments = List<Map<String, dynamic>>.from(data);
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> loadMatches() async {
    if (selectedTournamentId == null) return;
    try {
      final data = await supabase
          .from('tournament_matches')
          .select()
          .eq('tournament_id', selectedTournamentId!)
          .order('round_no');

      if (mounted) {
        setState(() {
          matches = List<Map<String, dynamic>>.from(data);
        });
      }
    } catch (_) {}
  }

  Future<void> saveWinner(int matchId, String winner) async {
    try {
      await supabase.from('tournament_matches').update({
        'winner': winner,
        'match_status': 'Completed',
      }).eq('id', matchId);

      await loadMatches();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            backgroundColor: Colors.green,
            content: Text('Result Saved Successfully')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> generateNextRound() async {
    if (selectedTournamentId == null) return;

    final currentRound = matches.isEmpty
        ? 1
        : matches
            .map((m) => m['round_no'] as int)
            .reduce((a, b) => a > b ? a : b);

    final currentRoundMatches =
        matches.where((m) => m['round_no'] == currentRound).toList();
    final completedMatches = currentRoundMatches
        .where((m) => m['winner'] != null && m['winner'].toString().isNotEmpty)
        .toList();

    if (completedMatches.length != currentRoundMatches.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                "All matches in the current round must be completed first")),
      );
      return;
    }

    if (completedMatches.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                "Tournament concluded or insufficient winners to form a new round")),
      );
      return;
    }

    final winners =
        completedMatches.map((m) => m['winner'].toString()).toList();
    final nextRound = currentRound + 1;

    final existingNextRound = matches.where((m) => m['round_no'] == nextRound);
    if (existingNextRound.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Round $nextRound already exists')),
      );
      return;
    }

    try {
      for (int i = 0; i < winners.length - 1; i += 2) {
        await supabase.from('tournament_matches').insert({
          'tournament_id': selectedTournamentId,
          'participant1': winners[i],
          'participant2': winners[i + 1],
          'round_no': nextRound,
          'match_status': 'Pending',
        });
      }

      await loadMatches();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            backgroundColor: Colors.green,
            content: Text('Round $nextRound Generated')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text("Match Results",
            style: TextStyle(color: textDark, fontWeight: FontWeight.w900)),
        actions: [
          if (selectedTournamentId != null && matches.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.next_plan, color: primaryBlue),
              tooltip: "Generate Next Round",
              onPressed: generateNextRound,
            )
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DropdownButtonFormField<int>(
                    value: selectedTournamentId,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none),
                    ),
                    hint: const Text("Select Tournament"),
                    items: tournaments.map((t) {
                      return DropdownMenuItem<int>(
                        value: t['id'],
                        child: Text(t['name']),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      setState(() {
                        selectedTournamentId = value;
                      });
                      await loadMatches();
                    },
                  ),
                ),
                Expanded(
                  child: matches.isEmpty
                      ? const Center(child: Text("No Matches Found"))
                      : ListView.builder(
                          itemCount: matches.length,
                          itemBuilder: (context, index) {
                            final match = matches[index];
                            final p1 = match['participant1'] ?? 'TBD';
                            final p2 = match['participant2'] ?? 'TBD';
                            final winner = match['winner'];
                            final isCompleted =
                                match['match_status'] == 'Completed';

                            return Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(.05),
                                      blurRadius: 10)
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("Round ${match['round_no']}",
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: primaryBlue)),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: isCompleted
                                                ? Colors.green.withOpacity(.12)
                                                : Colors.orange
                                                    .withOpacity(.12),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                              isCompleted
                                                  ? "Completed"
                                                  : "Pending",
                                              style: TextStyle(
                                                  color: isCompleted
                                                      ? Colors.green
                                                      : Colors.orange,
                                                  fontWeight: FontWeight.bold)),
                                        )
                                      ],
                                    ),
                                    const SizedBox(height: 15),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: winner == p1
                                                  ? Colors.green
                                                  : Colors.grey[200],
                                              foregroundColor: winner == p1
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                            onPressed: () =>
                                                saveWinner(match['id'], p1),
                                            child: Text(p1,
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                          ),
                                        ),
                                        const Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12),
                                          child: Text("VS",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.red)),
                                        ),
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: winner == p2
                                                  ? Colors.green
                                                  : Colors.grey[200],
                                              foregroundColor: winner == p2
                                                  ? Colors.white
                                                  : Colors.black87,
                                            ),
                                            onPressed: () =>
                                                saveWinner(match['id'], p2),
                                            child: Text(p2,
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

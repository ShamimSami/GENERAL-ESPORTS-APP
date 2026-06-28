import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateTournamentPage extends StatefulWidget {
  const CreateTournamentPage({super.key});

  @override
  State<CreateTournamentPage> createState() => _CreateTournamentPageState();
}

class _CreateTournamentPageState extends State<CreateTournamentPage> {
  final supabase = Supabase.instance.client;

  final nameController = TextEditingController();
  final gameController = TextEditingController();
  final maxController = TextEditingController();

  String registrationType = 'solo';
  DateTime? selectedDate;
  bool isLoading = false;

  Future<void> createTournament() async {
    if (nameController.text.isEmpty ||
        gameController.text.isEmpty ||
        maxController.text.isEmpty ||
        selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await supabase.from('tournaments').insert({
        'name': nameController.text.trim(),
        'game_name': gameController.text.trim(),
        'registration_type': registrationType,
        'max_participants': int.parse(maxController.text.trim()),
        'start_date': selectedDate!.toIso8601String(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Tournament Created Successfully"),
        ),
      );

      nameController.clear();
      gameController.clear();
      maxController.clear();
      setState(() {
        selectedDate = null;
        registrationType = 'solo';
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
      initialDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Widget inputField(String hint, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Tournament",
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            inputField("Tournament Name", nameController),
            const SizedBox(height: 15),
            inputField("Game Name", gameController),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: registrationType,
              decoration: const InputDecoration(
                labelText: "Registration Type",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'solo', child: Text("Solo")),
                DropdownMenuItem(value: 'team', child: Text("Team")),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    registrationType = val;
                  });
                }
              },
            ),
            const SizedBox(height: 15),
            inputField("Max Participants", maxController,
                keyboardType: TextInputType.number),
            const SizedBox(height: 15),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.grey),
              ),
              title: Text(
                selectedDate == null
                    ? "Select Start Date"
                    : selectedDate.toString().split(' ')[0],
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: pickDate,
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: isLoading ? null : createTournament,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("CREATE TOURNAMENT",
                        style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminScheduleSetupPage extends StatefulWidget {
  const AdminScheduleSetupPage({super.key});

  @override
  State<AdminScheduleSetupPage> createState() => _AdminScheduleSetupPageState();
}

class _AdminScheduleSetupPageState extends State<AdminScheduleSetupPage> {
  final supabase = Supabase.instance.client;
  final ImagePicker picker = ImagePicker();

  bool loading = true;
  bool saving = false;
  bool uploadingImage = false;

  List<Map<String, dynamic>> tournaments = [];
  Map<String, dynamic>? selectedTournament;

  DateTime? selectedDate;
  Uint8List? selectedPreviewBytes;

  final matchTimeController = TextEditingController();
  final stageController = TextEditingController();
  final detailsController = TextEditingController();
  final imageUrlController = TextEditingController();

  static const Color bg = Color(0xFFF3F6FA);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color accentRed = Color(0xFFFF2727);
  static const Color textDark = Color(0xFF112C70);
  static const Color textLight = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    loadTournaments();
  }

  @override
  void dispose() {
    matchTimeController.dispose();
    stageController.dispose();
    detailsController.dispose();
    imageUrlController.dispose();
    super.dispose();
  }

  Future<void> loadTournaments() async {
    try {
      if (mounted) {
        setState(() => loading = true);
      }

      final data = await supabase
          .from("tournaments")
          .select()
          .order("id", ascending: false);

      final loadedTournaments = List<Map<String, dynamic>>.from(data);

      Map<String, dynamic>? tournamentToSelect;

      if (loadedTournaments.isNotEmpty) {
        if (selectedTournament != null) {
          final selectedId = selectedTournament!["id"];

          final sameTournament = loadedTournaments.where(
            (item) => item["id"] == selectedId,
          );

          if (sameTournament.isNotEmpty) {
            tournamentToSelect = sameTournament.first;
          }
        }

        tournamentToSelect ??= loadedTournaments.firstWhere(
          (tournament) {
            final status =
                tournament["status"]?.toString().toLowerCase().trim();
            return status == "active" || status == "running";
          },
          orElse: () => loadedTournaments.first,
        );
      }

      if (!mounted) return;

      setState(() {
        tournaments = loadedTournaments;
        loading = false;
      });

      if (tournamentToSelect != null) {
        setState(() {
          setSelectedTournament(tournamentToSelect!);
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: accentRed,
          content: Text("Tournament load failed: $e"),
        ),
      );
    }
  }

  void setSelectedTournament(Map<String, dynamic> tournament) {
    selectedTournament = Map<String, dynamic>.from(tournament);
    selectedPreviewBytes = null;

    final rawDate = selectedTournament!["start_date"]?.toString();
    selectedDate = rawDate == null ? null : DateTime.tryParse(rawDate);

    matchTimeController.text =
        selectedTournament!["match_time"]?.toString() ?? "";
    stageController.text =
        selectedTournament!["tournament_stage"]?.toString() ?? "";
    detailsController.text =
        selectedTournament!["schedule_details"]?.toString() ?? "";
    imageUrlController.text =
        selectedTournament!["schedule_image_url"]?.toString() ?? "";
  }

  Future<void> pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  String _contentTypeFromExtension(String ext, String? mimeType) {
    if (mimeType != null && mimeType.trim().isNotEmpty) {
      return mimeType;
    }

    final lower = ext.toLowerCase();

    if (lower == "png") return "image/png";
    if (lower == "webp") return "image/webp";
    if (lower == "jpeg" || lower == "jpg") return "image/jpeg";

    return "image/jpeg";
  }

  Future<void> pickAndUploadBanner() async {
    if (selectedTournament == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a tournament first")),
      );
      return;
    }

    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      setState(() => uploadingImage = true);

      final Uint8List bytes = await pickedFile.readAsBytes();

      final fileExt = pickedFile.name.contains(".")
          ? pickedFile.name.split(".").last.toLowerCase()
          : "jpg";

      final tournamentId = selectedTournament!["id"];

      final fileName =
          "schedule_${tournamentId}_${DateTime.now().millisecondsSinceEpoch}.$fileExt";

      final storagePath = "schedule_banners/$fileName";

      await supabase.storage.from("tournament-banners").uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(
              contentType: _contentTypeFromExtension(
                fileExt,
                pickedFile.mimeType,
              ),
              upsert: true,
            ),
          );

      final publicUrl =
          supabase.storage.from("tournament-banners").getPublicUrl(storagePath);

      if (!mounted) return;

      setState(() {
        selectedPreviewBytes = bytes;
        imageUrlController.text = publicUrl;
        uploadingImage = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Banner uploaded. Press Save Schedule to save it."),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => uploadingImage = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: accentRed,
          content: Text("Banner upload failed: $e"),
        ),
      );
    }
  }

  Future<void> saveSchedule() async {
    if (selectedTournament == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a tournament")),
      );
      return;
    }

    setState(() => saving = true);

    try {
      final tournamentId = selectedTournament!["id"];

      final updatedData = {
        "start_date": selectedDate?.toIso8601String(),
        "match_time": matchTimeController.text.trim(),
        "tournament_stage": stageController.text.trim(),
        "schedule_details": detailsController.text.trim(),
        "schedule_image_url": imageUrlController.text.trim().isEmpty
            ? null
            : imageUrlController.text.trim(),
      };

      await supabase
          .from("tournaments")
          .update(updatedData)
          .eq("id", tournamentId);

      if (!mounted) return;

      setState(() {
        selectedTournament = {
          ...selectedTournament!,
          ...updatedData,
        };

        tournaments = tournaments.map((item) {
          if (item["id"] == tournamentId) {
            return {
              ...item,
              ...updatedData,
            };
          }
          return item;
        }).toList();

        saving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Schedule saved successfully"),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: accentRed,
          content: Text("Schedule update failed: $e"),
        ),
      );
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return "Select Start Date";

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
          "Schedule Setup",
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : tournaments.isEmpty
              ? const Center(
                  child: Text(
                    "No tournament found",
                    style: TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadTournaments,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: _mainCard(),
                  ),
                ),
    );
  }

  Widget _mainCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Select Tournament",
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: selectedTournament?["id"]?.toString(),
            isExpanded: true,
            decoration: _fieldDecoration("Select Tournament"),
            items: tournaments.map((tournament) {
              final id = tournament["id"]?.toString();
              final name = tournament["name"] ?? "Tournament";
              final game = tournament["game_name"] ?? "Game";
              final status = tournament["status"] ?? "active";

              return DropdownMenuItem<String>(
                value: id,
                child: Text(
                  "$name - $game • $status",
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (id) {
              if (id == null) return;

              final tournament = tournaments.firstWhere(
                (item) => item["id"].toString() == id,
              );

              setState(() {
                setSelectedTournament(tournament);
              });
            },
          ),
          const SizedBox(height: 18),
          const Text(
            "Tournament Schedule",
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: pickDate,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: primaryBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      formatDate(selectedDate),
                      style: TextStyle(
                        color: selectedDate == null ? textLight : textDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _inputField(
            "Match Time",
            matchTimeController,
            hint: "Example: 07:00 PM (BD Time)",
          ),
          const SizedBox(height: 12),
          _inputField(
            "Tournament Stage",
            stageController,
            hint: "Example: Group Stage - Round 1",
          ),
          const SizedBox(height: 12),
          TextField(
            controller: detailsController,
            maxLines: 7,
            decoration: _fieldDecoration(
              "Official Map Rotation / Schedule Details",
              hint:
                  "Example:\nBermuda / Erangel\nPurgatory / Miramar\nKalahari / Sanhok\nNexus / Vikendi",
            ),
          ),
          const SizedBox(height: 16),
          _bannerPreview(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: uploadingImage ? null : pickAndUploadBanner,
              icon: uploadingImage
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.image),
              label: Text(
                uploadingImage ? "UPLOADING..." : "UPLOAD SCHEDULE BANNER",
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryBlue,
                side: const BorderSide(color: primaryBlue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _inputField(
            "Schedule Banner Image URL",
            imageUrlController,
            hint: "Auto-filled after upload, or paste image URL",
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: saving ? null : saveSchedule,
              icon: saving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(
                saving ? "SAVING..." : "SAVE SCHEDULE",
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accentRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerPreview() {
    if (selectedPreviewBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.memory(
          selectedPreviewBytes!,
          height: 150,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    }

    final imageUrl = imageUrlController.text.trim();

    if (imageUrl.isEmpty) {
      return Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text(
            "No schedule banner selected",
            style: TextStyle(
              color: textLight,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        imageUrl,
        height: 150,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Center(
              child: Text(
                "Preview blocked. Check Supabase bucket public setting.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: accentRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _inputField(
    String label,
    TextEditingController controller, {
    String? hint,
  }) {
    return TextField(
      controller: controller,
      onChanged: (_) => setState(() {}),
      decoration: _fieldDecoration(label, hint: hint),
    );
  }

  InputDecoration _fieldDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_page.dart';
import 'register_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final supabase = Supabase.instance.client;

  static const Color bg = Color(0xFFF3F6FA);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color accent = Color(0xFFFF2727);
  static const Color textDark = Color(0xFF112C70);
  static const Color textLight = Color(0xFF5F728B);

  String name = "Guest User";
  String email = "Not logged in";
  String bio = "No bio added";
  String role = "user";
  String profileImage = "";

  bool loading = true;
  bool uploadingImage = false;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      setState(() {
        loading = false;
      });
      return;
    }

    try {
      final data = await supabase
          .from("profiles")
          .select()
          .eq("id", user.id)
          .maybeSingle();

      setState(() {
        email = user.email ?? "No Email";
        name = data?["name"] ?? user.email!.split("@")[0];
        bio = data?["bio"] ?? "No bio added";
        role = data?["role"] ?? "user";
        profileImage = data?["image_url"] ?? "";
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> pickAndUploadImage() async {
    final user = supabase.auth.currentUser;

    if (user == null) return;

    try {
      final picker = ImagePicker();

      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (image == null) return;

      setState(() {
        uploadingImage = true;
      });

      final bytes = await image.readAsBytes();
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.png";

      await supabase.storage.from("profiles").uploadBinary(
            fileName,
            bytes,
          );

      final imageUrl = supabase.storage.from("profiles").getPublicUrl(fileName);

      await supabase.from("profiles").upsert({
        "id": user.id,
        "image_url": imageUrl,
      });

      setState(() {
        profileImage = imageUrl;
        uploadingImage = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile picture updated"),
        ),
      );
    } catch (e) {
      setState(() {
        uploadingImage = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Future<void> logoutUser() async {
    await supabase.auth.signOut();

    if (!mounted) return;

    setState(() {
      name = "Guest User";
      email = "Not logged in";
      bio = "No bio added";
      role = "user";
      profileImage = "";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Logged out successfully"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool loggedIn = email != "Not logged in";

    return Scaffold(
      backgroundColor: bg,
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF001B7A),
                          Color(0xFF0034E6),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 55,
                                backgroundColor: Colors.white,
                                backgroundImage: profileImage.isNotEmpty
                                    ? NetworkImage(profileImage)
                                    : null,
                                child: profileImage.isEmpty
                                    ? Text(
                                        name.isNotEmpty
                                            ? name[0].toUpperCase()
                                            : "U",
                                        style: const TextStyle(
                                          fontSize: 42,
                                          fontWeight: FontWeight.w900,
                                          color: primaryBlue,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: InkWell(
                                onTap:
                                    uploadingImage ? null : pickAndUploadImage,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: accent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: uploadingImage
                                      ? const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color:
                                role == "admin" ? Colors.amber : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                role == "admin" ? Icons.verified : Icons.person,
                                size: 18,
                                color: role == "admin"
                                    ? Colors.black
                                    : primaryBlue,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                role == "admin" ? "ADMIN" : "USER",
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: role == "admin"
                                      ? Colors.black
                                      : primaryBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          bio,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (loggedIn)
                    _optionCard(
                      context,
                      Icons.edit,
                      "Edit Profile",
                      "/edit-profile",
                    ),

                  if (loggedIn)
                    _optionCard(
                      context,
                      Icons.emoji_events,
                      "Tournament Registration",
                      "/tournament-registration",
                    ),

                  if (loggedIn)
                    _optionCard(
                      context,
                      Icons.notifications,
                      "Notifications",
                      "/notifications",
                    ),

                  if (loggedIn)
                    _optionCard(
                      context,
                      Icons.security,
                      "Privacy & Security",
                      "/privacy",
                    ),

                  if (loggedIn)
                    _optionCard(
                      context,
                      Icons.support_agent,
                      "Support Center",
                      "/support",
                    ),

                  if (role == "admin")
                    _optionCard(
                      context,
                      Icons.admin_panel_settings,
                      "Admin Panel",
                      "/admin",
                    ),

                  const SizedBox(height: 24),

                  if (!loggedIn)
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LoginPage(),
                                  ),
                                );

                                loadUser();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text("LOGIN"),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RegisterPage(),
                                  ),
                                );

                                loadUser();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text("REGISTER"),
                            ),
                          ),
                        ),
                      ],
                    ),

                  if (loggedIn)
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: OutlinedButton.icon(
                          onPressed: logoutUser,
                          icon: const Icon(
                            Icons.logout,
                            color: accent,
                          ),
                          label: const Text(
                            "LOGOUT",
                            style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: accent,
                              width: 2,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  static Widget _optionCard(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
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
                color: primaryBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: primaryBlue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: textDark,
                  fontSize: 15,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: textLight,
            ),
          ],
        ),
      ),
    );
  }
}
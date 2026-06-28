import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Fixed import target mapping
import 'Admin_Pannal/tournament_management_page.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({
    super.key,
  });

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final supabase = Supabase.instance.client;

  static const Color bg = Color(0xFFF3F6FA);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color accent = Color(0xFFFF2727);
  static const Color textDark = Color(0xFF112C70);
  static const Color textLight = Color(0xFF5F728B);

  final titleController = TextEditingController();
  final bodyController = TextEditingController();

  bool sending = false;

  // SEND NOTIFICATION
  Future<void> sendNotification() async {
    if (titleController.text.trim().isEmpty ||
        bodyController.text.trim().isEmpty) {
      return;
    }

    setState(() {
      sending = true;
    });

    try {
      await supabase.from("notifications").insert({
        "title": titleController.text.trim(),
        "body": bodyController.text.trim(),
        "type": "live",
      });

      titleController.clear();
      bodyController.clear();

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Notification Sent",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }

    setState(() {
      sending = false;
    });
  }

  // DIALOG
  void openNotificationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            "Send Notification",
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: "Title",
                    filled: true,
                    fillColor: bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 16,
                ),
                TextField(
                  controller: bodyController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: "Message",
                    filled: true,
                    fillColor: bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "Cancel",
              ),
            ),
            ElevatedButton(
              onPressed: sending ? null : sendNotification,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
              ),
              child: sending
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      "Send",
                    ),
            ),
          ],
        );
      },
    );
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
          "Admin Panel",
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openNotificationDialog,
        backgroundColor: accent,
        icon: const Icon(
          Icons.notifications,
        ),
        label: const Text(
          "Notify",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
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
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "GENERAL ESPORTS",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                    "ADMIN CONTROL CENTER",
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 28,
            ),

            // QUICK STATS
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    icon: Icons.people,
                    title: "Users",
                    value: "1.2K",
                    color: primaryBlue,
                  ),
                ),
                const SizedBox(
                  width: 12,
                ),
                Expanded(
                  child: _statCard(
                    icon: Icons.live_tv,
                    title: "Streams",
                    value: "24",
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 12,
            ),
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    icon: Icons.emoji_events,
                    title: "Events",
                    value: "18",
                    color: Colors.green,
                  ),
                ),
                const SizedBox(
                  width: 12,
                ),
                Expanded(
                  child: _statCard(
                    icon: Icons.notifications,
                    title: "Alerts",
                    value: "Live",
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 30,
            ),
            const Text(
              "MANAGEMENT",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: textDark,
              ),
            ),
            const SizedBox(
              height: 18,
            ),

            // GRID
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.05,
              children: [
                _adminCard(
                  context,
                  icon: Icons.message,
                  title: "Messages",
                  subtitle: "User contact messages",
                  color: primaryBlue,
                  route: "/contact-dashboard",
                ),
                _adminCard(
                  context,
                  icon: Icons.notifications,
                  title: "Notifications",
                  subtitle: "Send alerts instantly",
                  color: accent,
                  route: "/notifications",
                ),
                _adminCard(
                  context,
                  icon: Icons.workspace_premium,
                  title: "Packages",
                  subtitle: "Premium management",
                  color: Colors.orange,
                  route: "/app",
                ),
                // FIXED: Direct custom onTap implementation safely added inside the standard _adminCard setup
                _adminCard(
                  context,
                  icon: Icons.emoji_events,
                  title: "Tournaments",
                  subtitle: "Manage esports events",
                  color: Colors.green,
                  route: "DIRECT_NAV",
                  customOnTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TournamentManagementPage(),
                      ),
                    );
                  },
                ),
                _adminCard(
                  context,
                  icon: Icons.analytics,
                  title: "Analytics",
                  subtitle: "App statistics",
                  color: Colors.purple,
                  route: "/watch-history",
                ),
                _adminCard(
                  context,
                  icon: Icons.favorite,
                  title: "Favorites",
                  subtitle: "User favorites",
                  color: Colors.pink,
                  route: "/favorite",
                ),
              ],
            ),
            const SizedBox(
              height: 32,
            ),

            // STATUS
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: 0.05,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "SYSTEM STATUS",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Text(
                        "Supabase Connected",
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Text(
                        "Notification System Active",
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Text(
                        "Realtime Database Online",
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 80,
            ),
          ],
        ),
      ),
    );
  }

  // ADMIN CARD (Maintained exact parameters, safely adding an optional custom click handler callback)
  static Widget _adminCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String route,
    VoidCallback? customOnTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        if (customOnTap != null) {
          customOnTap();
        } else {
          Navigator.pushNamed(
            context,
            route,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.04,
              ),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withValues(
                  alpha: 0.12,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                icon,
                color: color,
                size: 30,
              ),
            ),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: textDark,
              ),
            ),
            const SizedBox(
              height: 6,
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color: textLight,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // STAT CARD
  static Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(
                alpha: 0.12,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(
            height: 14,
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(
            height: 6,
          ),
          Text(
            title,
            style: const TextStyle(
              color: textLight,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

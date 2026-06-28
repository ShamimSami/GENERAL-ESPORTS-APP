import 'package:flutter/material.dart';

class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});

  @override
  State<PrivacyPage> createState() =>
      _PrivacyPageState();
}

class _PrivacyPageState
    extends State<PrivacyPage> {
  static const Color bg =
      Color(0xFFF3F6FA);

  static const Color primaryBlue =
      Color(0xFF0034E6);

  static const Color accent =
      Color(0xFFFF2727);

  static const Color textDark =
      Color(0xFF112C70);

  static const Color textLight =
      Color(0xFF5F728B);

  bool notifications = true;
  bool twoFactor = false;
  bool profilePublic = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: bg,

        title: const Text(
          "Privacy & Security",

          style: TextStyle(
            fontWeight:
                FontWeight.w900,

            color: textDark,
          ),
        ),
      ),

      body: ListView(
        padding:
            const EdgeInsets.all(16),

        children: [
          // HEADER

          Container(
            width: double.infinity,

            padding:
                const EdgeInsets.all(
              24,
            ),

            decoration: BoxDecoration(
              gradient:
                  const LinearGradient(
                colors: [
                  Color(0xFF001B7A),
                  Color(0xFF0034E6),
                ],
              ),

              borderRadius:
                  BorderRadius.circular(
                28,
              ),
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                const Text(
                  "PRIVACY &\nSECURITY",

                  style: TextStyle(
                    fontSize: 32,
                    height: 1,
                    fontWeight:
                        FontWeight
                            .w900,

                    color:
                        Colors.white,
                  ),
                ),

                const SizedBox(
                  height: 16,
                ),

                const Text(
                  "Manage your account privacy, notifications and security preferences.",

                  style: TextStyle(
                    color:
                        Colors.white70,

                    height: 1.6,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // SETTINGS

          _switchCard(
            icon:
                Icons.notifications_active,
            title:
                "Push Notifications",

            subtitle:
                "Receive livestream and esports alerts.",

            value: notifications,

            onChanged: (v) {
              setState(() {
                notifications = v;
              });
            },
          ),

          _switchCard(
            icon:
                Icons.security,
            title:
                "Two Factor Authentication",

            subtitle:
                "Extra protection for your account.",

            value: twoFactor,

            onChanged: (v) {
              setState(() {
                twoFactor = v;
              });
            },
          ),

          _switchCard(
            icon:
                Icons.public,
            title:
                "Public Profile",

            subtitle:
                "Allow others to view your profile.",

            value: profilePublic,

            onChanged: (v) {
              setState(() {
                profilePublic = v;
              });
            },
          ),

          const SizedBox(height: 10),

          // ACTIONS

          _actionCard(
            Icons.lock_reset,
            "Reset Password",
            "Change your account password.",
            Colors.orange,
            () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Password reset feature coming soon",
                  ),
                ),
              );
            },
          ),

          _actionCard(
            Icons.logout,
            "Logout From All Devices",
            "Secure your account from every device.",
            Colors.purple,
            () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Logged out from all devices",
                  ),
                ),
              );
            },
          ),

          _actionCard(
            Icons.delete_forever,
            "Delete Account",
            "Permanently remove your account.",
            accent,
            () {
              showDialog(
                context: context,

                builder: (_) {
                  return AlertDialog(
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        20,
                      ),
                    ),

                    title: const Text(
                      "Delete Account?",
                    ),

                    content:
                        const Text(
                      "This action cannot be undone.",
                    ),

                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                          );
                        },

                        child:
                            const Text(
                          "Cancel",
                        ),
                      ),

                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                          );

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Account deletion request sent",
                              ),
                            ),
                          );
                        },

                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              accent,
                        ),

                        child:
                            const Text(
                          "Delete",
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),

          const SizedBox(height: 28),

          // INFO CARD

          Container(
            width: double.infinity,

            padding:
                const EdgeInsets.all(
              22,
            ),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(
                24,
              ),

              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withValues(
                    alpha: 0.05,
                  ),

                  blurRadius: 10,

                  offset:
                      const Offset(
                    0,
                    5,
                  ),
                ),
              ],
            ),

            child: const Column(
              children: [
                Icon(
                  Icons.shield,
                  color: primaryBlue,
                  size: 44,
                ),

                SizedBox(height: 14),

                Text(
                  "Your Data Is Protected",

                  textAlign:
                      TextAlign.center,

                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight
                            .w900,

                    color:
                        textDark,
                  ),
                ),

                SizedBox(height: 10),

                Text(
                  "We use secure systems to protect your esports profile, packages and account information.",

                  textAlign:
                      TextAlign.center,

                  style: TextStyle(
                    color:
                        textLight,

                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _switchCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>
        onChanged,
  }) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      padding:
          const EdgeInsets.all(
        18,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          24,
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(
              alpha: 0.05,
            ),

            blurRadius: 10,

            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            padding:
                const EdgeInsets.all(
              14,
            ),

            decoration: BoxDecoration(
              color:
                  primaryBlue.withValues(
                alpha: 0.1,
              ),

              borderRadius:
                  BorderRadius.circular(
                18,
              ),
            ),

            child: Icon(
              icon,
              color: primaryBlue,
              size: 28,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [
                Text(
                  title,

                  style:
                      const TextStyle(
                    fontSize: 16,

                    fontWeight:
                        FontWeight
                            .w900,

                    color:
                        textDark,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                Text(
                  subtitle,

                  style:
                      const TextStyle(
                    color:
                        textLight,

                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          Switch(
            value: value,
            activeColor:
                primaryBlue,

            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _actionCard(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        margin:
            const EdgeInsets.only(
          bottom: 18,
        ),

        padding:
            const EdgeInsets.all(
          18,
        ),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withValues(
                alpha: 0.05,
              ),

              blurRadius: 10,

              offset:
                  const Offset(0, 5),
            ),
          ],
        ),

        child: Row(
          children: [
            Container(
              padding:
                  const EdgeInsets.all(
                14,
              ),

              decoration:
                  BoxDecoration(
                color:
                    color.withValues(
                  alpha: 0.12,
                ),

                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),

              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [
                  Text(
                    title,

                    style:
                        const TextStyle(
                      fontSize: 16,

                      fontWeight:
                          FontWeight
                              .w900,

                      color:
                          textDark,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Text(
                    subtitle,

                    style:
                        const TextStyle(
                      color:
                          textLight,

                      height: 1.5,
                    ),
                  ),
                ],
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
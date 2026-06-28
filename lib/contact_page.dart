import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({
    super.key,
  });

  @override
  State<ContactPage> createState() =>
      _ContactPageState();
}

class _ContactPageState
    extends State<ContactPage> {
  final supabase =
      Supabase.instance.client;

  bool isLoading = false;

  final TextEditingController
      nameController =
      TextEditingController();

  final TextEditingController
      emailController =
      TextEditingController();

  final TextEditingController
      messageController =
      TextEditingController();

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

  // =========================
  // YOUR SOCIAL LINKS
  // =========================

  static const String facebookUrl =
      "https://www.facebook.com/general.es.bd";

  static const String discordUrl =
      "https://discord.com/invite/w4rwQSKZtQ";

  static const String youtubeUrl =
      "https://www.youtube.com/@generaleverywhere";

  static const String websiteUrl =
      "https://generalesports.com/";

  Future<void> sendMessage() async {
    final name =
        nameController.text.trim();

    final email =
        emailController.text.trim();

    final message =
        messageController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        message.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Please fill all fields",
          ),
        ),
      );

      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await supabase
          .from("contact_messages")
          .insert({
        "name": name,
        "email": email,
        "message": message,
      });

      if (!mounted) return;

      nameController.clear();
      emailController.clear();
      messageController.clear();

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          backgroundColor:
              Colors.green,

          content: Text(
            "Message Sent Successfully",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor: accent,
          content: Text(
            e.toString(),
          ),
        ),
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(
          children: [
            // HERO SECTION

            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(
                28,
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
                    "CONTACT\nGENERAL ESPORTS",

                    style: TextStyle(
                      fontSize: 34,
                      height: 1,
                      fontWeight:
                          FontWeight
                              .w900,
                      color:
                          Colors.white,
                    ),
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  const Text(
                    "Let's build professional esports tournaments, broadcasts and gaming experiences together.",

                    style: TextStyle(
                      color:
                          Colors.white70,
                      height: 1.7,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),

                    decoration:
                        BoxDecoration(
                      color: accent,

                      borderRadius:
                          BorderRadius.circular(
                        50,
                      ),
                    ),

                    child: const Text(
                      "AVAILABLE 24/7",

                      style: TextStyle(
                        color:
                            Colors.white,
                        fontWeight:
                            FontWeight
                                .w900,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 26,
            ),

            // CONTACT CARDS

            _contactCard(
              Icons.email_outlined,
              "Email",
              "generalesports@gmail.com",
            ),

            _contactCard(
              Icons.language,
              "Website",
              "www.generalesports.com",
            ),

            _contactCard(
              Icons.facebook,
              "Facebook",
              "fb.com/generalesports",
            ),

            _contactCard(
              Icons.phone,
              "Phone",
              "+880123456789",
            ),

            const SizedBox(
              height: 28,
            ),

            // MESSAGE FORM

            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(
                24,
              ),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(
                  28,
                ),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(
                      alpha: 0.05,
                    ),

                    blurRadius: 12,

                    offset:
                        const Offset(
                      0,
                      5,
                    ),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [
                  const Text(
                    "SEND MESSAGE",

                    style: TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight
                              .w900,

                      color:
                          textDark,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  const Text(
                    "Reach out to our esports production team anytime.",

                    style: TextStyle(
                      color:
                          textLight,
                    ),
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  _inputField(
                    "Your Name",
                    controller:
                        nameController,
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  _inputField(
                    "Your Email",
                    controller:
                        emailController,
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  _inputField(
                    "Your Message",
                    controller:
                        messageController,
                    maxLines: 5,
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  SizedBox(
                    width:
                        double.infinity,

                    height: 54,

                    child:
                        ElevatedButton(
                      onPressed:
                          isLoading
                              ? null
                              : sendMessage,

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            accent,

                        foregroundColor:
                            Colors.white,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),
                        ),
                      ),

                      child: isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,

                              child:
                                  CircularProgressIndicator(
                                strokeWidth:
                                    2,
                                color:
                                    Colors.white,
                              ),
                            )
                          : const Text(
                              "SEND MESSAGE",

                              style:
                                  TextStyle(
                                fontWeight:
                                    FontWeight.w900,

                                letterSpacing:
                                    1,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 28,
            ),

            // SOCIAL SECTION

            Container(
              width: double.infinity,

              padding:
                  const EdgeInsets.all(
                24,
              ),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(
                  28,
                ),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(
                      alpha: 0.05,
                    ),

                    blurRadius: 12,

                    offset:
                        const Offset(
                      0,
                      5,
                    ),
                  ),
                ],
              ),

              child: Column(
                children: [
                  const Text(
                    "FOLLOW US",

                    style: TextStyle(
                      fontSize: 22,
                      fontWeight:
                          FontWeight
                              .w900,

                      color:
                          textDark,
                    ),
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceAround,

                    children: [
                      _socialButton(
                        icon:
                            Icons.facebook,

                        color:
                            primaryBlue,

                        url:
                            facebookUrl,
                      ),

                      _socialButton(
                        icon:
                            Icons.discord,

                        color:
                            Colors.indigo,

                        url:
                            discordUrl,
                      ),

                      _socialButton(
                        icon: Icons
                            .play_circle_fill,

                        color:
                            Colors.red,

                        url:
                            youtubeUrl,
                      ),

                      _socialButton(
                        icon:
                            Icons.language,

                        color:
                            Colors.green,

                        url:
                            websiteUrl,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 28,
            ),

            // INFO CARD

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

              child: const Column(
                children: [
                  Icon(
                    Icons.verified,
                    color:
                        Colors.white,
                    size: 52,
                  ),

                  SizedBox(
                    height: 16,
                  ),

                  Text(
                    "Professional Esports Production",

                    textAlign:
                        TextAlign.center,

                    style: TextStyle(
                      fontSize: 24,

                      fontWeight:
                          FontWeight
                              .w900,

                      color:
                          Colors.white,
                    ),
                  ),

                  SizedBox(
                    height: 12,
                  ),

                  Text(
                    "We provide tournament management, esports broadcasts, live overlays, realtime statistics and gaming production services across Bangladesh.",

                    textAlign:
                        TextAlign.center,

                    style: TextStyle(
                      color:
                          Colors.white70,

                      height: 1.7,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 30,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _contactCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 16,
      ),

      padding:
          const EdgeInsets.all(
        20,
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

            blurRadius: 12,

            offset:
                const Offset(
              0,
              5,
            ),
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
              color: primaryBlue
                  .withValues(
                alpha: 0.1,
              ),

              borderRadius:
                  BorderRadius.circular(
                18,
              ),
            ),

            child: Icon(
              icon,
              color:
                  primaryBlue,
            ),
          ),

          const SizedBox(
            width: 16,
          ),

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
                    fontWeight:
                        FontWeight
                            .w900,

                    fontSize: 16,

                    color:
                        textDark,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  value,

                  style:
                      const TextStyle(
                    color:
                        textLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _inputField(
    String hint, {
    int maxLines = 1,
    TextEditingController?
        controller,
  }) {
    return TextField(
      controller: controller,

      maxLines: maxLines,

      decoration:
          InputDecoration(
        hintText: hint,

        filled: true,

        fillColor: bg,

        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            18,
          ),

          borderSide:
              BorderSide.none,
        ),
      ),
    );
  }

  static Widget _socialButton({
    required IconData icon,
    required Color color,
    required String url,
  }) {
    return GestureDetector(
      onTap: () async {
        final Uri uri =
            Uri.parse(url);

        await launchUrl(
          uri,
          mode:
              LaunchMode.externalApplication,
        );
      },

      child: Container(
        width: 62,
        height: 62,

        decoration: BoxDecoration(
          color:
              color.withValues(
            alpha: 0.12,
          ),

          borderRadius:
              BorderRadius.circular(
            20,
          ),
        ),

        child: Icon(
          icon,
          color: color,
          size: 30,
        ),
      ),
    );
  }
}
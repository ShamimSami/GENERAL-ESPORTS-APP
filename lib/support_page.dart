import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() =>
      _SupportPageState();
}

class _SupportPageState
    extends State<SupportPage> {
  final supabase =
      Supabase.instance.client;

  bool isLoading = false;

  // CONTROLLERS

  final TextEditingController
      nameController =
      TextEditingController();

  final TextEditingController
      emailController =
      TextEditingController();

  final TextEditingController
      messageController =
      TextEditingController();

  // COLORS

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

  @override
  void initState() {
    super.initState();

    final user =
        supabase.auth.currentUser;

    if (user != null) {
      emailController.text =
          user.email ?? "";
    }
  }

  // SEND SUPPORT REQUEST

  Future<void>
      sendSupportRequest() async {
    final user =
        supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Please login first",
          ),
        ),
      );

      return;
    }

    if (nameController.text
            .isEmpty ||
        emailController.text
            .isEmpty ||
        messageController.text
            .isEmpty) {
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
          .from(
            "support_messages",
          )
          .insert({
        "user_id": user.id,

        "name":
            nameController.text,

        "email":
            emailController.text,

        "message":
            messageController.text,
      });

      nameController.clear();
      messageController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          backgroundColor:
              Colors.green,

          content: Text(
            "Support request submitted successfully",
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          backgroundColor:
              accent,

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
  Widget build(
    BuildContext context,
  ) {
    final faqs = [
      {
        "question":
            "How do I book an esports package?",

        "answer":
            "Go to the package section, choose your preferred package and place your order.",
      },

      {
        "question":
            "Can I customize tournament graphics?",

        "answer":
            "Yes. We provide fully customizable esports overlays and graphics.",
      },

      {
        "question":
            "Do you provide livestream production?",

        "answer":
            "Yes. We provide complete livestream production and broadcast solutions.",
      },

      {
        "question":
            "How can I contact support?",

        "answer":
            "You can contact us through phone, email or the support form below.",
      },
    ];

    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: bg,

        title: const Text(
          "Support Center",

          style: TextStyle(
            fontWeight:
                FontWeight.w900,

            color: textDark,
          ),
        ),
      ),

      body: ListView(
        padding:
            const EdgeInsets.all(
          16,
        ),

        children: [
          // HEADER

          Container(
            width:
                double.infinity,

            padding:
                const EdgeInsets.all(
              24,
            ),

            decoration:
                BoxDecoration(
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
                  "SUPPORT\nCENTER",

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
                  "Need help? Contact our esports support team anytime for livestream, graphics and tournament related assistance.",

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

          const SizedBox(
            height: 28,
          ),

          // CONTACT CARDS

          Row(
            children: [
              Expanded(
                child: _contactCard(
                  Icons.phone,
                  "Call Us",
                  "+880 1627 498083",
                  Colors.green,
                ),
              ),

              const SizedBox(
                width: 14,
              ),

              Expanded(
                child: _contactCard(
                  Icons.email,
                  "Email",
                  "info@generalesportsbd.com",
                  accent,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 28,
          ),

          // SUPPORT FORM

          Container(
            width:
                double.infinity,

            padding:
                const EdgeInsets.all(
              22,
            ),

            decoration:
                BoxDecoration(
              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(
                24,
              ),

              boxShadow: [
                BoxShadow(
                  color:
                      Colors.black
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
                  "SEND SUPPORT REQUEST",

                  style: TextStyle(
                    fontSize: 18,

                    fontWeight:
                        FontWeight
                            .w900,

                    color:
                        textDark,
                  ),
                ),

                const SizedBox(
                  height: 18,
                ),

                _inputField(
                  "Your Name",
                  Icons.person_outline,
                  controller:
                      nameController,
                ),

                const SizedBox(
                  height: 16,
                ),

                _inputField(
                  "Your Email",
                  Icons.email_outlined,
                  controller:
                      emailController,
                ),

                const SizedBox(
                  height: 16,
                ),

                _inputField(
                  "Describe your issue",
                  Icons.edit_note,

                  controller:
                      messageController,

                  maxLines: 5,
                ),

                const SizedBox(
                  height: 22,
                ),

                SizedBox(
                  width:
                      double.infinity,

                  height: 54,

                  child:
                      ElevatedButton.icon(
                    onPressed:
                        isLoading
                            ? null
                            : sendSupportRequest,

                    icon: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,

                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2,

                              color:
                                  Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.send,
                          ),

                    label: Text(
                      isLoading
                          ? "SENDING..."
                          : "SEND REQUEST",

                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight
                                .w900,

                        fontSize: 15,
                      ),
                    ),

                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          primaryBlue,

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
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 28,
          ),

          // FAQ

          const Text(
            "FREQUENTLY ASKED QUESTIONS",

            style: TextStyle(
              fontSize: 18,

              fontWeight:
                  FontWeight.w900,

              color: textDark,
            ),
          ),

          const SizedBox(
            height: 18,
          ),

          ...faqs.map(
            (faq) {
              return Container(
                margin:
                    const EdgeInsets.only(
                  bottom: 16,
                ),

                decoration:
                    BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(
                    22,
                  ),

                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black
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

                child: ExpansionTile(
                  title: Text(
                    faq["question"]
                        .toString(),

                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight
                              .w800,

                      color:
                          textDark,
                    ),
                  ),

                  children: [
                    Padding(
                      padding:
                          const EdgeInsets.all(
                        16,
                      ),

                      child: Text(
                        faq["answer"]
                            .toString(),

                        style:
                            const TextStyle(
                          color:
                              textLight,

                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(
            height: 30,
          ),
        ],
      ),
    );
  }

  // CONTACT CARD

  static Widget _contactCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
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
                Colors.black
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

      child: Column(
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

              shape:
                  BoxShape.circle,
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
            title,

            style: const TextStyle(
              fontWeight:
                  FontWeight.w900,

              color: textDark,
            ),
          ),

          const SizedBox(
            height: 8,
          ),

          Text(
            value,

            textAlign:
                TextAlign.center,

            style: const TextStyle(
              color: textLight,

              fontSize: 12,

              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // INPUT FIELD

  static Widget _inputField(
    String hint,
    IconData icon, {
    int maxLines = 1,

    required TextEditingController
        controller,
  }) {
    return TextField(
      controller:
          controller,

      maxLines: maxLines,

      decoration: InputDecoration(
        hintText: hint,

        prefixIcon: Icon(
          icon,
          color: primaryBlue,
        ),

        filled: true,
        fillColor: bg,

        border: OutlineInputBorder(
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
}
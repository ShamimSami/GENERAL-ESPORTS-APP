import 'package:flutter/material.dart';

class FeaturesPage extends StatelessWidget {
  const FeaturesPage({super.key});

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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        backgroundColor:
            Colors.white,

        elevation: 1,

        title: Image.asset(
          "assets/General_Esports_logo_withname.png",

          height: 45,
        ),

        centerTitle: false,
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(16),

        child: Column(
          children: [
            const SizedBox(
              height: 10,
            ),

            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 30,

                  fontWeight:
                      FontWeight.w900,
                ),

                children: [
                  TextSpan(
                    text:
                        "PUBG MOBILE ",

                    style: TextStyle(
                      color:
                          primaryBlue,
                    ),
                  ),

                  TextSpan(
                    text:
                        "FEATURES",

                    style: TextStyle(
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 18,
            ),

            const Text(
              "At General Esports, we enhance competitive gaming with real-time data, from player stats and live scoreboards to MVP highlights and in-depth analytics.",

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                fontSize: 14,

                color: textDark,

                height: 1.6,
              ),
            ),

            const SizedBox(
              height: 28,
            ),

            _featureCard(
              image:
                  "assets/features/observingplayer.jpg",

              title:
                  "Observed Player",

              desc:
                  "All the necessary information about the observing player in one place: photo or player camera, Eliminations, Damage and grenade elims.",

              reverse: false,
            ),

            _featureCard(
              image:
                  "assets/features/elimsalert.jpg",

              title:
                  "Elimination Alerts",

              desc:
                  "Stay updated with real-time pop-up alerts showing team name, logo, eliminations, and death rank whenever a team gets eliminated.",

              reverse: true,
            ),

            _featureCard(
              image:
                  "assets/features/fraggers.jpg",

              title:
                  "Fragging Alerts",

              desc:
                  "Get instant notifications when a player frags with real-time updates and esports graphics.",

              reverse: false,
            ),

            _featureCard(
              image:
                  "assets/features/livestats.jpg",

              title:
                  "Real-time Stats",

              desc:
                  "List of all teams and players status including alive, damaged, knock and overall match stats.",

              reverse: true,
            ),

            _featureCard(
              image:
                  "assets/features/battlebar.jpg",

              title:
                  "Battle Bar",

              desc:
                  "Provides statistics about the game including alive teams, damage, death and leading team.",

              reverse: false,
            ),

            _featureCard(
              image:
                  "assets/features/api.jpg",

              title:
                  "Star Players",

              desc:
                  "Post match top players in different categories with complete statistics and player information.",

              reverse: true,
            ),

            const SizedBox(
              height: 28,
            ),

            // HIRE US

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
                    Color(
                      0xFF001B7A,
                    ),

                    Color(
                      0xFF0034E6,
                    ),
                  ],
                ),

                borderRadius:
                    BorderRadius.circular(
                  24,
                ),
              ),

              child: Column(
                children: [
                  const Text(
                    "HIRE US",

                    style: TextStyle(
                      color:
                          Colors.white,

                      fontSize: 28,

                      fontWeight:
                          FontWeight
                              .w900,
                    ),
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  const Text(
                    "Give your viewers a big-game feel in your daily live streams!",

                    textAlign:
                        TextAlign.center,

                    style: TextStyle(
                      color:
                          Colors.white70,

                      height: 1.6,
                    ),
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  TextField(
                    decoration:
                        _input(
                      "Your Name",
                    ),
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  TextField(
                    decoration:
                        _input(
                      "Your Email",
                    ),
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  TextField(
                    maxLines: 4,

                    decoration:
                        _input(
                      "Your Message",
                    ),
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  SizedBox(
                    width:
                        double.infinity,

                    height: 52,

                    child:
                        ElevatedButton(
                      onPressed:
                          () {},

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            accent,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            16,
                          ),
                        ),
                      ),

                      child:
                          const Text(
                        "SEND IT",

                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight
                                  .w900,

                          color:
                              Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 30,
            ),

            // FOOTER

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
                  20,
                ),
              ),

              child: Column(
                children: [
                  Image.asset(
                    "assets/General_Esports_logo_withname.png",

                    height: 55,
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  const Text(
                    "At General esports, we set the standard for esports excellence.",

                    textAlign:
                        TextAlign.center,

                    style: TextStyle(
                      color:
                          textLight,
                    ),
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  const Text(
                    "Phone: +880 1627 498083",

                    style: TextStyle(
                      color:
                          textDark,

                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  const Text(
                    "Email: info@generalesportsbd.com",

                    style: TextStyle(
                      color:
                          textDark,
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  const Text(
                    "Copyright © 2025 General esports.",

                    style: TextStyle(
                      color:
                          textLight,

                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }

  static Widget _featureCard({
    required String image,
    required String title,
    required String desc,
    required bool reverse,
  }) {
    final content = [
      Expanded(
        flex: 5,

        child: Padding(
          padding:
              const EdgeInsets.all(
            22,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            mainAxisAlignment:
                MainAxisAlignment
                    .center,

            children: [
              Text(
                title,

                style:
                    const TextStyle(
                  fontSize: 24,

                  fontWeight:
                      FontWeight
                          .w900,

                  color:
                      primaryBlue,
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              Container(
                width: 60,
                height: 4,
                color: accent,
              ),

              const SizedBox(
                height: 18,
              ),

              Text(
                desc,

                style:
                    const TextStyle(
                  color:
                      textLight,

                  height: 1.7,

                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),

      Expanded(
        flex: 4,

        child: Padding(
          padding:
              const EdgeInsets.all(
            20,
          ),

          child: ClipRRect(
            borderRadius:
                BorderRadius.circular(
              20,
            ),

            child: Image.asset(
              image,

              fit: BoxFit.cover,

              height: 240,
            ),
          ),
        ),
      ),
    ];

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 22,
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
              alpha: 0.06,
            ),

            blurRadius: 18,

            offset:
                const Offset(
              0,
              6,
            ),
          ),
        ],
      ),

      child: LayoutBuilder(
        builder:
            (context, constraints) {
          if (constraints.maxWidth <
              700) {
            return Column(
              children: [
                content[1],
                content[0],
              ],
            );
          }

          return Row(
            children: reverse
                ? content.reversed
                    .toList()
                : content,
          );
        },
      ),
    );
  }

  static InputDecoration _input(
    String hint,
  ) {
    return InputDecoration(
      hintText: hint,

      filled: true,

      fillColor: Colors.white,

      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(
          16,
        ),

        borderSide:
            BorderSide.none,
      ),
    );
  }
}
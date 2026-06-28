import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationsPage
    extends StatefulWidget {
  const NotificationsPage({
    super.key,
  });

  @override
  State<NotificationsPage>
      createState() =>
          _NotificationsPageState();
}

class _NotificationsPageState
    extends State<NotificationsPage> {
  final supabase =
      Supabase.instance.client;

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

  bool isLoading = true;

  List<Map<String, dynamic>>
      notifications = [];

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void>
      loadNotifications() async {
    try {
      final data =
          await supabase
              .from(
                "notifications",
              )
              .select()
              .order(
                "created_at",
                ascending: false,
              );

      setState(() {
        notifications =
            List<Map<String, dynamic>>
                .from(data);

        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  Future<void>
      removeNotification(
    int index,
  ) async {
    final item =
        notifications[index];

    try {
      await supabase
          .from("notifications")
          .delete()
          .eq("id", item["id"]);

      setState(() {
        notifications.removeAt(
          index,
        );
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Notification removed",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  Future<void> clearAll()
      async {
    try {
      await supabase
          .from("notifications")
          .delete()
          .neq("id", 0);

      setState(() {
        notifications.clear();
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "All notifications cleared",
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  IconData getIcon(
    String type,
  ) {
    switch (type) {
      case "live":
        return Icons.live_tv;

      case "package":
        return Icons.verified;

      case "tournament":
        return Icons.emoji_events;

      case "history":
        return Icons.history;

      case "security":
        return Icons.security;

      default:
        return Icons.notifications;
    }
  }

  Color getColor(
    String type,
  ) {
    switch (type) {
      case "live":
        return accent;

      case "package":
        return Colors.green;

      case "tournament":
        return primaryBlue;

      case "history":
        return Colors.orange;

      case "security":
        return Colors.purple;

      default:
        return primaryBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: bg,

        title: const Text(
          "Notifications",

          style: TextStyle(
            fontWeight:
                FontWeight.w900,

            color: textDark,
          ),
        ),

        actions: [
          if (notifications
              .isNotEmpty)
            TextButton(
              onPressed:
                  clearAll,

              child: const Text(
                "Clear All",

                style: TextStyle(
                  color: accent,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),
        ],
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : notifications.isEmpty
              ? _emptyState()
              : ListView(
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
                          const EdgeInsets
                              .all(
                        24,
                      ),

                      decoration:
                          BoxDecoration(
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
                          28,
                        ),
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [
                          const Text(
                            "LIVE\nNOTIFICATIONS",

                            style:
                                TextStyle(
                              fontSize:
                                  32,

                              height: 1,

                              fontWeight:
                                  FontWeight
                                      .w900,

                              color:
                                  Colors
                                      .white,
                            ),
                          ),

                          const SizedBox(
                            height: 16,
                          ),

                          const Text(
                            "Stay updated with esports events, livestreams, package updates and security alerts.",

                            style:
                                TextStyle(
                              color:
                                  Colors
                                      .white70,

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

                    // LIST

                    ...notifications
                        .asMap()
                        .entries
                        .map(
                      (entry) {
                        final index =
                            entry.key;

                        final item =
                            entry.value;

                        final type =
                            item["type"] ??
                                "";

                        return Container(
                          margin:
                              const EdgeInsets.only(
                            bottom: 18,
                          ),

                          padding:
                              const EdgeInsets.all(
                            18,
                          ),

                          decoration:
                              BoxDecoration(
                            color:
                                Colors
                                    .white,

                            borderRadius:
                                BorderRadius.circular(
                              24,
                            ),

                            boxShadow: [
                              BoxShadow(
                                color: Colors
                                    .black
                                    .withValues(
                                  alpha:
                                      0.05,
                                ),

                                blurRadius:
                                    12,

                                offset:
                                    const Offset(
                                  0,
                                  5,
                                ),
                              ),
                            ],
                          ),

                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
                              Container(
                                padding:
                                    const EdgeInsets
                                        .all(
                                  14,
                                ),

                                decoration:
                                    BoxDecoration(
                                  color:
                                      getColor(
                                    type,
                                  ).withValues(
                                    alpha:
                                        0.12,
                                  ),

                                  borderRadius:
                                      BorderRadius.circular(
                                    18,
                                  ),
                                ),

                                child: Icon(
                                  getIcon(
                                    type,
                                  ),

                                  color:
                                      getColor(
                                    type,
                                  ),

                                  size:
                                      28,
                                ),
                              ),

                              const SizedBox(
                                width: 14,
                              ),

                              Expanded(
                                child:
                                    Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      item["title"] ??
                                          "",

                                      style:
                                          const TextStyle(
                                        fontSize:
                                            17,

                                        fontWeight:
                                            FontWeight.w900,

                                        color:
                                            textDark,
                                      ),
                                    ),

                                    const SizedBox(
                                      height:
                                          10,
                                    ),

                                    Text(
                                      item["body"] ??
                                          "",

                                      style:
                                          const TextStyle(
                                        color:
                                            textLight,

                                        height:
                                            1.6,
                                      ),
                                    ),

                                    const SizedBox(
                                      height:
                                          14,
                                    ),

                                    Row(
                                      children: [
                                        TextButton.icon(
                                          onPressed:
                                              () {},

                                          icon:
                                              const Icon(
                                            Icons
                                                .visibility,
                                            size:
                                                18,
                                          ),

                                          label:
                                              const Text(
                                            "VIEW",
                                          ),

                                          style:
                                              TextButton.styleFrom(
                                            foregroundColor:
                                                primaryBlue,
                                          ),
                                        ),

                                        const SizedBox(
                                          width:
                                              6,
                                        ),

                                        TextButton.icon(
                                          onPressed:
                                              () {
                                            removeNotification(
                                              index,
                                            );
                                          },

                                          icon:
                                              const Icon(
                                            Icons
                                                .delete_outline,
                                            size:
                                                18,
                                          ),

                                          label:
                                              const Text(
                                            "REMOVE",
                                          ),

                                          style:
                                              TextButton.styleFrom(
                                            foregroundColor:
                                                accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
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

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(
          24,
        ),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [
            Icon(
              Icons
                  .notifications_off,

              size: 90,

              color: primaryBlue
                  .withValues(
                alpha: 0.3,
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            const Text(
              "No Notifications",

              style: TextStyle(
                fontSize: 26,

                fontWeight:
                    FontWeight.w900,

                color: textDark,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            const Text(
              "Your esports alerts and updates will appear here.",

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                color: textLight,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
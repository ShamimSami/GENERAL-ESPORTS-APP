import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ContactDashboardPage
    extends StatefulWidget {
  const ContactDashboardPage({
    super.key,
  });

  @override
  State<ContactDashboardPage>
      createState() =>
          _ContactDashboardPageState();
}

class _ContactDashboardPageState
    extends State<
      ContactDashboardPage
    > {
  final supabase =
      Supabase.instance.client;

  bool loading = true;

  List messages = [];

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

    loadMessages();
  }

  // LOAD MESSAGES

  Future<void> loadMessages() async {
    try {
      final data =
          await supabase
              .from(
                "contact_messages",
              )
              .select()
              .order(
                "created_at",
                ascending: false,
              );

      setState(() {
        messages = data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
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

  // DELETE MESSAGE

  Future<void> deleteMessage(
    dynamic id,
  ) async {
    try {
      await supabase
          .from(
            "contact_messages",
          )
          .delete()
          .eq("id", id);

      loadMessages();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          backgroundColor:
              Colors.green,
          content: Text(
            "Message Deleted",
          ),
        ),
      );
    } catch (e) {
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        backgroundColor:
            Colors.white,

        elevation: 0,

        centerTitle: true,

        title: const Text(
          "Contact Dashboard",

          style: TextStyle(
            color: textDark,
            fontWeight:
                FontWeight.w900,
          ),
        ),

        iconTheme: const IconThemeData(
          color: textDark,
        ),
      ),

      body: loading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : messages.isEmpty
          ? const Center(
              child: Text(
                "No Messages Yet",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: loadMessages,

              child: ListView.builder(
                padding:
                    const EdgeInsets.all(
                  16,
                ),

                itemCount:
                    messages.length,

                itemBuilder:
                    (context, index) {
                  final msg =
                      messages[index];

                  return Container(
                    margin:
                        const EdgeInsets.only(
                      bottom: 16,
                    ),

                    padding:
                        const EdgeInsets.all(
                      18,
                    ),

                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        24,
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: Colors
                              .black
                              .withValues(
                            alpha: 0.05,
                          ),

                          blurRadius:
                              10,

                          offset:
                              const Offset(
                            0,
                            4,
                          ),
                        ),
                      ],
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [
                        Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,

                              decoration:
                                  BoxDecoration(
                                color:
                                    primaryBlue
                                        .withValues(
                                  alpha:
                                      0.1,
                                ),

                                shape:
                                    BoxShape
                                        .circle,
                              ),

                              child:
                                  Center(
                                child: Text(
                                  msg["name"][
                                          0]
                                      .toUpperCase(),

                                  style:
                                      const TextStyle(
                                    fontSize:
                                        22,

                                    fontWeight:
                                        FontWeight
                                            .w900,

                                    color:
                                        primaryBlue,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [
                                  Text(
                                    msg["name"] ??
                                        "",

                                    style:
                                        const TextStyle(
                                      fontSize:
                                          18,

                                      fontWeight:
                                          FontWeight
                                              .w900,

                                      color:
                                          textDark,
                                    ),
                                  ),

                                  const SizedBox(
                                    height:
                                        4,
                                  ),

                                  Text(
                                    msg["email"] ??
                                        "",

                                    style:
                                        const TextStyle(
                                      color:
                                          textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            IconButton(
                              onPressed:
                                  () {
                                deleteMessage(
                                  msg["id"],
                                );
                              },

                              icon:
                                  const Icon(
                                Icons.delete,
                                color:
                                    accent,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        Container(
                          width:
                              double.infinity,

                          padding:
                              const EdgeInsets.all(
                            16,
                          ),

                          decoration:
                              BoxDecoration(
                            color:
                                bg,

                            borderRadius:
                                BorderRadius.circular(
                              18,
                            ),
                          ),

                          child: Text(
                            msg["message"] ??
                                "",

                            style:
                                const TextStyle(
                              height:
                                  1.7,

                              color:
                                  textDark,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 14,
                        ),

                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 16,
                              color:
                                  textLight,
                            ),

                            const SizedBox(
                              width: 6,
                            ),

                            Expanded(
                              child: Text(
                                msg["created_at"] ??
                                    "",

                                style:
                                    const TextStyle(
                                  color:
                                      textLight,

                                  fontSize:
                                      12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
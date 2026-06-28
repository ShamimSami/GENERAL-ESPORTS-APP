import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() =>
      _EditProfilePageState();
}

class _EditProfilePageState
    extends State<EditProfilePage> {
  final supabase =
      Supabase.instance.client;

  bool isLoading = false;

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

  static const Color dummy =
    textLight;
  // CONTROLLERS

  final TextEditingController
      nameController =
      TextEditingController();

  final TextEditingController
      emailController =
      TextEditingController();

  final TextEditingController
      phoneController =
      TextEditingController();

  final TextEditingController
      bioController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // LOAD PROFILE

  Future<void> loadProfile() async {
    final user =
        supabase.auth.currentUser;

    if (user == null) return;

    try {
      final data =
          await supabase
              .from("profiles")
              .select()
              .eq("id", user.id)
              .maybeSingle();

      if (data != null) {
        nameController.text =
            data["name"] ?? "";

        phoneController.text =
            data["phone"] ?? "";

        bioController.text =
            data["bio"] ?? "";
      }

      emailController.text =
          user.email ?? "";
    } catch (e) {
      debugPrint(
        e.toString(),
      );
    }

    if (mounted) {
      setState(() {});
    }
  }

  // SAVE PROFILE

  Future<void> saveProfile() async {
    final user =
        supabase.auth.currentUser;

    if (user == null) return;

    setState(() {
      isLoading = true;
    });

    try {
      // UPDATE EMAIL

      if (emailController.text !=
          user.email) {
        await supabase.auth
            .updateUser(
          UserAttributes(
            email:
                emailController.text,
          ),
        );
      }

      // CHECK PROFILE EXISTS

      final existing =
          await supabase
              .from("profiles")
              .select()
              .eq("id", user.id)
              .maybeSingle();

      // INSERT OR UPDATE

      if (existing == null) {
        await supabase
            .from("profiles")
            .insert({
          "id": user.id,

          "name":
              nameController.text,

          "phone":
              phoneController.text,

          "bio":
              bioController.text,
        });
      } else {
        await supabase
            .from("profiles")
            .update({
          "name":
              nameController.text,

          "phone":
              phoneController.text,

          "bio":
              bioController.text,
        })
            .eq(
          "id",
          user.id,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          backgroundColor:
              Colors.green,

          content: Text(
            "Profile Updated Successfully",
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
    return Scaffold(
      backgroundColor: bg,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: bg,

        title: const Text(
          "Edit Profile",

          style: TextStyle(
            fontWeight:
                FontWeight.w900,

            color: textDark,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(
          16,
        ),

        child: Column(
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
                children: [
                  CircleAvatar(
                    radius: 50,

                    backgroundColor:
                        Colors.white,

                    child: Text(
                      nameController
                              .text
                              .isEmpty
                          ? "G"
                          : nameController
                              .text[0]
                              .toUpperCase(),

                      style:
                          const TextStyle(
                        fontSize: 38,

                        fontWeight:
                            FontWeight
                                .w900,

                        color:
                            primaryBlue,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 18,
                  ),

                  const Text(
                    "Edit Your Profile",

                    style: TextStyle(
                      fontSize: 24,

                      fontWeight:
                          FontWeight
                              .w900,

                      color:
                          Colors.white,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  const Text(
                    "Update your esports identity and profile information.",

                    textAlign:
                        TextAlign.center,

                    style: TextStyle(
                      color:
                          Colors.white70,

                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            _inputCard(
              "Full Name",
              Icons.person_outline,
              nameController,
            ),

            _inputCard(
              "Email Address",
              Icons.email_outlined,
              emailController,
            ),

            _inputCard(
              "Phone Number",
              Icons.phone_outlined,
              phoneController,
            ),

            _inputCard(
              "Bio",
              Icons.edit_note,
              bioController,
              maxLines: 4,
            ),

            const SizedBox(
              height: 24,
            ),

            SizedBox(
              width:
                  double.infinity,

              height: 56,

              child:
                  ElevatedButton.icon(
                onPressed:
                    isLoading
                        ? null
                        : saveProfile,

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
                        Icons.save,
                      ),

                label: Text(
                  isLoading
                      ? "SAVING..."
                      : "SAVE PROFILE",

                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight
                            .w900,

                    fontSize: 16,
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
                      20,
                    ),
                  ),
                ),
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

  // INPUT CARD

  static Widget _inputCard(
    String title,
    IconData icon,
    TextEditingController
        controller, {
    int maxLines = 1,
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

      decoration:
          BoxDecoration(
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

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        children: [
          Row(
            children: [
              Icon(
                icon,
                color:
                    primaryBlue,
              ),

              const SizedBox(
                width: 10,
              ),

              Text(
                title,

                style:
                    const TextStyle(
                  fontSize: 15,

                  fontWeight:
                      FontWeight
                          .w900,

                  color:
                      textDark,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 14,
          ),

          TextField(
            controller:
                controller,

            maxLines: maxLines,

            decoration:
                InputDecoration(
              filled: true,

              fillColor:
                  bg,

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
          ),
        ],
      ),
    );
  }
}
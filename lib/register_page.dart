import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() =>
      _RegisterPageState();
}

class _RegisterPageState
    extends State<RegisterPage> {
  final TextEditingController email =
      TextEditingController();

  final TextEditingController pass =
      TextEditingController();

  final TextEditingController confirmPass =
      TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  bool loading = false;

  final supabase = Supabase.instance.client;

  // =========================
  // EMAIL VALIDATION
  // =========================

  bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@gmail\.com$',
    );

    return emailRegex.hasMatch(
      email.trim(),
    );
  }

  // =========================
  // REGISTER FUNCTION
  // =========================

  Future<void> register() async {
    // EMPTY FIELD CHECK

    if (email.text.isEmpty ||
        pass.text.isEmpty ||
        confirmPass.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Fill all fields",
          ),
        ),
      );

      return;
    }

    // EMAIL CHECK

    if (!isValidEmail(email.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Enter valid Gmail",
          ),
        ),
      );

      return;
    }

    // PASSWORD LENGTH

    if (pass.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password must be at least 6 characters",
          ),
        ),
      );

      return;
    }

    // PASSWORD MATCH

    if (pass.text != confirmPass.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Passwords do not match",
          ),
        ),
      );

      return;
    }

    try {
      setState(() {
        loading = true;
      });

      // =========================
      // CHECK EXISTING USER
      // =========================

      final methods =
          await supabase.auth.signInWithPassword(
        email: email.text.trim(),
        password: pass.text.trim(),
      );

      if (methods.user != null) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Account already exists. Please login.",
            ),
          ),
        );

        setState(() {
          loading = false;
        });

        return;
      }
    }

    catch (_) {}

    try {
      // =========================
      // SIGN UP
      // =========================

      await supabase.auth.signUp(
        email: email.text.trim(),
        password: pass.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Verification email sent",
          ),
        ),
      );

      Navigator.pop(context);
    }

    // =========================
    // AUTH ERROR
    // =========================

    on AuthException catch (e) {
      String errorMessage = e.message;

      if (e.message.contains(
        "User already registered",
      )) {
        errorMessage =
            "This Gmail already has an account";
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
        ),
      );
    }

    // =========================
    // OTHER ERROR
    // =========================

    catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Signup failed. Check internet or Supabase settings.",
          ),
        ),
      );

      debugPrint(e.toString());
    }

    finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // =========================
  // UI
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF2F6FC),

      appBar: AppBar(
        elevation: 0,
        backgroundColor:
            const Color(0xFFF2F6FC),

        title: const Text(
          "Register",
        ),
      ),

      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 390,

            margin: const EdgeInsets.all(20),

            padding: const EdgeInsets.all(25),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius:
                  BorderRadius.circular(24),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                    0.05,
                  ),

                  blurRadius: 15,

                  offset: const Offset(
                    0,
                    5,
                  ),
                ),
              ],
            ),

            child: Column(
              mainAxisSize:
                  MainAxisSize.min,

              children: [
                // =========================
                // TITLE
                // =========================

                const Text(
                  "Create Account",

                  style: TextStyle(
                    fontSize: 28,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Register with real Gmail account",

                  style: TextStyle(
                    color:
                        Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 30),

                // =========================
                // EMAIL
                // =========================

                TextField(
                  controller: email,

                  decoration: InputDecoration(
                    labelText: "Gmail",

                    hintText:
                        "example@gmail.com",

                    prefixIcon: const Icon(
                      Icons.email,
                    ),

                    border:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // =========================
                // PASSWORD
                // =========================

                TextField(
                  controller: pass,
                  obscureText:
                      obscurePassword,

                  decoration: InputDecoration(
                    labelText: "Password",

                    prefixIcon: const Icon(
                      Icons.lock,
                    ),

                    border:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),

                    suffixIcon:
                        IconButton(
                      icon: Icon(
                        obscurePassword
                            ? Icons
                                .visibility_off
                            : Icons
                                .visibility,
                      ),

                      onPressed: () {
                        setState(() {
                          obscurePassword =
                              !obscurePassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // =========================
                // CONFIRM PASSWORD
                // =========================

                TextField(
                  controller:
                      confirmPass,

                  obscureText:
                      obscureConfirmPassword,

                  decoration: InputDecoration(
                    labelText:
                        "Confirm Password",

                    prefixIcon: const Icon(
                      Icons.lock_outline,
                    ),

                    border:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),

                    suffixIcon:
                        IconButton(
                      icon: Icon(
                        obscureConfirmPassword
                            ? Icons
                                .visibility_off
                            : Icons
                                .visibility,
                      ),

                      onPressed: () {
                        setState(() {
                          obscureConfirmPassword =
                              !obscureConfirmPassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // =========================
                // REGISTER BUTTON
                // =========================

                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    onPressed:
                        loading
                            ? null
                            : register,

                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.green,

                      foregroundColor:
                          Colors.white,

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                          14,
                        ),
                      ),
                    ),

                    child:
                        loading
                            ? const CircularProgressIndicator(
                                color:
                                    Colors.white,
                              )
                            : const Text(
                                "Create Account",

                                style:
                                    TextStyle(
                                  fontSize:
                                      16,

                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),
                  ),
                ),

                const SizedBox(height: 18),

                // =========================
                // LOGIN TEXT
                // =========================

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .center,

                  children: [
                    const Text(
                      "Already have account?",
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.pop(
                          context,
                        );
                      },

                      child: const Text(
                        "Login",
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
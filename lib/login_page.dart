import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController email = TextEditingController();
  final TextEditingController pass = TextEditingController();

  bool obscurePassword = true;
  bool loading = false;

  final supabase = Supabase.instance.client;

  bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@gmail\.com$',
    );

    return emailRegex.hasMatch(email);
  }

  Future<void> login() async {
    if (email.text.isEmpty || pass.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enter email and password"),
        ),
      );
      return;
    }

    if (!isValidEmail(email.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enter valid Gmail"),
        ),
      );
      return;
    }

    try {
      setState(() {
        loading = true;
      });

      final response = await supabase.auth.signInWithPassword(
        email: email.text.trim(),
        password: pass.text.trim(),
      );

      // =========================
      // EMAIL VERIFY CHECK
      // =========================

      if (response.user?.emailConfirmedAt == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Please verify your email first",
            ),
          ),
        );

        setState(() {
          loading = false;
        });

        return;
      }

      // =========================
      // LOGIN SUCCESS
      // =========================

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login Successful"),
        ),
      );

      Navigator.pushReplacementNamed(context, "/app");
    }

    // =========================
    // AUTH ERROR
    // =========================

    on AuthException catch (e) {
      String errorMessage = e.message;

      if (e.message.contains("Invalid login credentials")) {
        errorMessage =
            "Wrong email or password";
      }

      if (e.message.contains("Email not confirmed")) {
        errorMessage =
            "Verify your email first";
      }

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FC),

      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 380,

            margin: const EdgeInsets.all(20),

            padding: const EdgeInsets.all(25),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius: BorderRadius.circular(24),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                // =========================
                // LOGO
                // =========================

                Image.asset(
                "assets/general_esports_logo_withname.png",
                height: 85,
              ),

                const SizedBox(height: 25),

                // =========================
                // TITLE
                // =========================

                const Text(
                  "Login Account",

                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Welcome back to General Esports",

                  style: TextStyle(
                    color: Colors.grey.shade600,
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

                    hintText: "example@gmail.com",

                    prefixIcon: const Icon(Icons.email),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // =========================
                // PASSWORD
                // =========================

                TextField(
                  controller: pass,
                  obscureText: obscurePassword,

                  decoration: InputDecoration(
                    labelText: "Password",

                    prefixIcon: const Icon(Icons.lock),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),

                    suffixIcon: IconButton(
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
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

                const SizedBox(height: 28),

                // =========================
                // LOGIN BUTTON
                // =========================

                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    onPressed:
                        loading ? null : login,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),

                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text(
                            "Login",

                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 18),

                // =========================
                // REGISTER BUTTON
                // =========================

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [
                    const Text(
                      "Don't have an account?",
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) =>
                                const RegisterPage(),
                          ),
                        );
                      },

                      child: const Text(
                        "Register",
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
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // =========================
  // EMAIL VALIDATION
  // =========================
  bool isValidEmail(String email) {
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$');

    return emailRegex.hasMatch(email.trim());
  }

  // =========================
  // SIGN UP
  // =========================
  Future<String?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      email = email.trim();

      // Gmail validation
      if (!isValidEmail(email)) {
        return "Enter a valid Gmail address";
      }

      // Password validation
      if (password.length < 6) {
        return "Password must be at least 6 characters";
      }

      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: null,
      );

      // User created
      if (response.user != null) {
        return "Verification email sent";
      }

      return "Signup failed";
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return "Something went wrong";
    }
  }

  // =========================
  // LOGIN
  // =========================
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      email = email.trim();

      // Gmail validation
      if (!isValidEmail(email)) {
        return "Invalid Gmail address";
      }

      final response =
          await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // Check verification
      if (response.user != null &&
          response.user!.emailConfirmedAt == null) {
        return "Please verify your email first";
      }

      return null; // success
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return "Something went wrong";
    }
  }

  // =========================
  // LOGOUT
  // =========================
  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  // =========================
  // CURRENT USER
  // =========================
  User? get currentUser {
    return _supabase.auth.currentUser;
  }

  // =========================
  // CHECK LOGIN
  // =========================
  bool isLoggedIn() {
    return _supabase.auth.currentSession != null;
  }

  // =========================
  // RESET PASSWORD
  // =========================
  Future<String?> resetPassword(String email) async {
    try {
      email = email.trim();

      if (!isValidEmail(email)) {
        return "Invalid Gmail address";
      }

      await _supabase.auth.resetPasswordForEmail(email);

      return "Password reset email sent";
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return "Something went wrong";
    }
  }
}
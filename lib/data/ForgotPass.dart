import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Forgotpass extends StatefulWidget {
  const Forgotpass({super.key});

  @override
  State<Forgotpass> createState() => _ForgotpassState();
}

class _ForgotpassState extends State<Forgotpass> {
  final TextEditingController emailCon = TextEditingController();

  @override
  void dispose() {
    emailCon.dispose();
    super.dispose();
  }

  Future<void> passwordReset() async {
    if (emailCon.text.isEmpty || !emailCon.text.contains("@")) {
      showDialog(
        context: context,
        builder: (context) => const AlertDialog(
          content: Text("Please enter a valid email address"),
        ),
      );
      return;
    }

    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: emailCon.text.trim());

      showDialog(
        context: context,
        builder: (context) {
          return const AlertDialog(
            content: Text("✅ Password reset link sent! Check your Email."),
          );
        },
      );
    } on FirebaseAuthException catch (e) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(content: Text("⚠️ ${e.message}"));
        },
      );
    }
  }

  // Colors
  final Color brown = const Color(0xFF603813);
  final Color darkGray = const Color(0xFF4F4C4D);
  final Color coolGray = const Color(0xFF8E98A8);
  final Color black = const Color(0xFF000000);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: coolGray.withOpacity(0.05),
      body: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              padding: const EdgeInsets.all(20),
              width: 350,
              height: 250,
              color: Colors.white.withOpacity(0.8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Enter your Email and we will send you a password reset link.",
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: emailCon,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      labelText: "Email",
                      labelStyle: const TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  MaterialButton(
                    onPressed: passwordReset,
                    child: Container(
                      width: 150,
                      height: 45,
                      decoration: BoxDecoration(
                        color: brown,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "Reset Password",
                        style: GoogleFonts.montserrat(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

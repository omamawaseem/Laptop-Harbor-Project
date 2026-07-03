import 'dart:ui';
import 'package:pract25/data/ForgotPass.dart';
import 'package:pract25/data/HomePage.dart';
import 'package:pract25/navigation_menu.dart';
import 'package:pract25/sharedPreferences.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pract25/Onboarding.dart';
import 'package:pract25/data/SignUp.dart';
import 'package:pract25/main.dart';

import '../database.dart';

class Loginpage extends StatefulWidget {
  const Loginpage({super.key});

  @override
  State<Loginpage> createState() => _LoginpageState();
}

class _LoginpageState extends State<Loginpage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadUserdata();
  }

  void loadUserdata() async {
    SharedPreferenceHelper prefs = SharedPreferenceHelper();
    String? saveEmail = await prefs.getUserEmail();
    if (saveEmail != null) {
      setState(() {
        emailCon.text = saveEmail;
        rememberMe = true;
      });
    }
  }

  final Color brown = const Color(0xFF603813);
  final Color darkGray = const Color(0xFF4F4C4D);
  final Color coolGray = const Color(0xFF8E98A8);
  final Color black = const Color(0xFF000000);
  final TextEditingController emailCon = TextEditingController();
  final TextEditingController passCon = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  bool rememberMe = false;
  bool isLoading = false;
  bool showPass = true;


  login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: emailCon.text.trim(),
        password: passCon.text.trim(),
      );

      User? currentUser = userCredential.user;
      if (currentUser != null) {
        // ✅ Fetch user details from Firestore
        var userSnapshot =
        await DatabaseMethods().getUserDetailsByEmail(emailCon.text.trim());

        if (userSnapshot.docs.isNotEmpty) {
          var userData = userSnapshot.docs[0].data() as Map<String, dynamic>?;

          if (userData != null) {
            SharedPreferenceHelper prefs = SharedPreferenceHelper();
            await prefs.saveUserId(userData["id"] ?? "");
            await prefs.saveUserName(userData["name"] ?? "");
            await prefs.saveUserEmail(userData["email"] ?? "");
            await prefs.saveUserImage(userData["image"] ?? "");
          }
        }
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => NavigationMenu()),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login Successful!")),
      );
    } on FirebaseAuthException catch (e) {
      String message = "";
      if (e.code == 'user-not-found') {
        message = "No user found for that email.";
      } else if (e.code == 'wrong-password') {
        message = "Wrong password! Try again.";
      } else {
        message = e.message ?? "Login failed.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Scaffold(
          backgroundColor: coolGray.withOpacity(0.05),
          body: Center(
            child: Form(
              key: _formKey,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    width: 350,
                    color: Colors.white.withOpacity(0.8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          "Images/Logo.png",
                          height: 120,
                          // width: 150,
                        ),
                        Text(
                          "Login",
                          style: GoogleFonts.montserrat(
                            fontWeight: FontWeight.bold,
                            fontSize: 32,
                            color: brown,
                          ),
                        ),

                        SizedBox(height: 10),

                        // EMAIL FIELD
                        TextFormField(
                          keyboardType: TextInputType.emailAddress,

                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter your email address";
                            } else if (!value.contains("@")) {
                              return "Please enter a valid email address";
                            } else {
                              return null;
                            }
                          },
                          controller: emailCon,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                          ),
                          decoration: InputDecoration(
                            labelText: "Email or username",
                            labelStyle: const TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                            ),
                            hintText: "Enter email or username",
                            hintStyle: const TextStyle(color: Colors.black),
                            prefixIcon: Icon(
                              Icons.email,
                              color: darkGray,
                              size: 20,
                            ),
                            filled: true,
                            fillColor: Colors.black.withOpacity(0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),

                        // PASSWORD FIELD
                        SizedBox(height: 10),
                        TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please fill this field";
                            }
                            return null;
                          },
                          controller: passCon,
                          obscureText: showPass,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                          ),

                          decoration: InputDecoration(
                            labelText: "Password",
                            labelStyle: const TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                            ),
                            hintText: "Enter password",
                            hintStyle: const TextStyle(color: Colors.black),
                            filled: true,
                            prefixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  if (showPass) {
                                    showPass = false;
                                  } else {
                                    showPass = true;
                                  }
                                });
                              },
                              icon: Icon(
                                showPass == true
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 20,
                                color: darkGray,
                              ),
                            ),
                            fillColor: Colors.black.withOpacity(0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        SizedBox(height: 10),
                        // SignUp Button
                        GestureDetector(
                          onTap: () {
                            login();
                          },

                          child: Container(
                            width: double.infinity,
                            height: 40,
                            decoration: BoxDecoration(
                              color: brown,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "Login",
                              style: GoogleFonts.montserrat(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          // children: [
                          //   Text("Don't have an account? ", style: TextStyle(color: darkGray),),
                          //
                          children: [
                           Row(
                             mainAxisAlignment: MainAxisAlignment.center,
                             children: [

                               Checkbox(
                                 value: rememberMe,
                                 activeColor: brown,
                                 onChanged: (value) {
                                   setState(() {
                                     rememberMe = value ?? false;
                                   });
                                 },
                               ),

                               const Text("Remember Me"),
                             ],
                           ),
                            TextButton(
                              onPressed: () {
                                /// TODO: Navigate to Login page
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Forgotpass(),
                                  ),
                                );
                              },

                              child: Text(
                                "Forgot Password",
                                style: TextStyle(
                                  color: brown,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

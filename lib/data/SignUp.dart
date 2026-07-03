import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pract25/data/HomePage.dart';
import 'package:pract25/data/LoginPage.dart';
import 'package:pract25/navigation_menu.dart';
import 'package:pract25/sharedPreferences.dart';
import 'package:random_string/random_string.dart';

import '../database.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final Color brown = const Color(0xFF603813);
  final Color darkGray = const Color(0xFF4F4C4D);
  final Color coolGray = const Color(0xFF8E98A8);

  TextEditingController nameCon = TextEditingController();
  TextEditingController emailCon = TextEditingController();
  TextEditingController passCon = TextEditingController();

  String? name, email, password;
  bool showPass = true;
  final _formKey = GlobalKey<FormState>();

  register() async {
    if (name != null && email != null && password != null) {
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
            email: email!, password: password!);
String id = randomAlphaNumeric(10);
        await SharedPreferenceHelper().saveUserId(id);
        await SharedPreferenceHelper().saveUserName(name!);
        await SharedPreferenceHelper().saveUserEmail(email!);
        await SharedPreferenceHelper().saveUserImage("../Images/person.png");
        Map<String,dynamic> userInfoMap ={
          "id" : id,
          "name" : nameCon.text,
          "email" : emailCon.text,
          "password": passCon.text,
          "image" : "../Images/person.png"
        };
        await DatabaseMethods().addUserDetails(userInfoMap, id);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const NavigationMenu()),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text("Registered Successfully"),
          ),
        );

        nameCon.clear();
        emailCon.clear();
        passCon.clear();
        setState(() {
          name = null;
          email = null;
          password = null;
        });
      } on FirebaseAuthException catch (e) {
        String message = "";
        if (e.code == "weak-password") {
          message = "Password is too weak";
        } else if (e.code == "email-already-in-use") {
          message = "The email already exists!";
        } else {
          message = "Error: ${e.message}";
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text(message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Scaffold(
          backgroundColor: coolGray.withOpacity(0.05),
          body:  Center(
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
                          ),
                          Text(
                            "Sign Up",
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.bold,
                              fontSize: 32,
                              color: brown,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // NAME FIELD
                          TextFormField(
                            controller: nameCon,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please fill this field";
                              }
                              return null;
                            },
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                            ),
                            decoration: InputDecoration(
                              labelText: "Name",
                              labelStyle: const TextStyle(
                                color: Colors.black,
                                fontSize: 15,
                              ),
                              hintText: "Enter your name",
                              hintStyle: const TextStyle(color: Colors.black),
                              prefixIcon: Icon(Icons.person,
                                  color: darkGray, size: 20),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // EMAIL FIELD
                          TextFormField(
                            controller: emailCon,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your email address";
                              } else if (!value.contains("@")) {
                                return "Please enter a valid email address";
                              }
                              return null;
                            },
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                            ),
                            decoration: InputDecoration(
                              labelText: "Email",
                              labelStyle: const TextStyle(
                                color: Colors.black,
                                fontSize: 15,
                              ),
                              hintText: "Enter email address",
                              hintStyle: const TextStyle(color: Colors.black),
                              prefixIcon: Icon(Icons.email,
                                  color: darkGray, size: 20),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // PASSWORD FIELD
                          TextFormField(
                            controller: passCon,
                            obscureText: showPass,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please fill this field";
                              }
                              return null;
                            },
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
                              prefixIcon:
                              Icon(Icons.lock, color: darkGray, size: 20),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    showPass = !showPass;
                                  });
                                },
                                icon: Icon(
                                  showPass
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  size: 20,
                                  color: darkGray,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),

                          // SIGNUP BUTTON
                          GestureDetector(
                            onTap: () {
                              if (_formKey.currentState!.validate()) {
                                setState(() {
                                  name = nameCon.text.trim();
                                  email = emailCon.text.trim();
                                  password = passCon.text.trim();
                                });
                                register();
                              }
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
                                "Sign Up",
                                style: GoogleFonts.montserrat(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // NAVIGATE TO LOGIN
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Already have an account? ",
                                  style: TextStyle(color: darkGray)),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => Loginpage()),
                                  );
                                },
                                child: Text(
                                  "Login",
                                  style: TextStyle(
                                      color: brown,
                                      fontWeight: FontWeight.bold),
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

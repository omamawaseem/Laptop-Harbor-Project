import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pract25/data/SignUp.dart';
import 'package:pract25/sharedPreferences.dart';
import '../AuthMethods.dart';
import '../Custom_Header.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? username, userimage, userEmail;

  final Color brown = const Color(0xFF603813);
  final Color darkGray = const Color(0xFF4F4C4D);
  final Color coolGray = const Color(0xFF8E98A8);
  final Color black = const Color(0xFF000000);

  final ImagePicker _picker = ImagePicker();
  File? selectedImage;

  getontheload() async {
    username = await SharedPreferenceHelper().getUserName();
    userimage = await SharedPreferenceHelper().getUserImage();
    userEmail = await SharedPreferenceHelper().getUserEmail();
    setState(() {});
  }

  Future getImage() async {
    var image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImage = File(image.path);
      setState(() {});
    }
  }

  @override
  void initState() {
    getontheload();
    super.initState();
  }

  Widget buildInfoCard(IconData icon, String label, String value) {
    return Material(
      elevation: 3.1,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 35, color: brown),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          color: darkGray,
                          fontSize: 14,
                          fontWeight: FontWeight.w500)),
                  Text(value,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: black)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildActionCard(IconData icon, String text, Function() onTap,
      {Color? color}) {
    return Material(
      elevation: 3.1,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color ?? Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, size: 30, color: brown),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: black),
                ),
              ),
              const Icon(Icons.chevron_right, size: 28, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: coolGray.withOpacity(0.05),
      appBar: CustomAppBar(
        title: "${username}" ?? "Profile",
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.06, vertical: screenHeight * 0.03),
          child: (username == null || userEmail == null)
              ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: brown),
              const SizedBox(height: 15),
              Text("No profile data found. Please log in again.",
                  style: TextStyle(color: darkGray, fontSize: 16)),
            ],
          )
              : SingleChildScrollView(
            child: Column(
              children: [
                Text(
                  'My Profile',
                  style: TextStyle(
                      color: brown,
                      fontSize: screenWidth * 0.07,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: screenHeight * 0.03),

                // Profile Image
                GestureDetector(
                  onTap: getImage,
                  child: CircleAvatar(
                    radius: screenWidth * 0.18,
                    backgroundColor: coolGray.withOpacity(0.3),
                    backgroundImage: selectedImage != null
                        ? FileImage(selectedImage!)
                        : (userimage != null
                        ? NetworkImage(userimage!)
                        : const AssetImage("../Images/person.png"))
                    as ImageProvider,
                  ),
                ),

                SizedBox(height: screenHeight * 0.04),

                // Info Cards
                buildInfoCard(Icons.person, "Name", username ?? ""),
                SizedBox(height: screenHeight * 0.025),
                buildInfoCard(Icons.email_outlined, "Email", userEmail ?? ""),

                SizedBox(height: screenHeight * 0.05),

                // Action Buttons
                buildActionCard(Icons.logout, "Logout", () async {
                  await AuthMethods().signOut().then((value) {
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const Signup()));
                  });
                }, color: Colors.red.withOpacity(0.1)),

                SizedBox(height: screenHeight * 0.02),

                buildActionCard(Icons.delete_outlined, "Delete Account",
                        () async {
                      await AuthMethods().deleteAccount().then((value) {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const Signup()));
                      });
                    }, color: Colors.red.withOpacity(0.15)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:pract25/admin_pages/admin_login.dart';
import 'package:pract25/admin_pages/dashboard.dart';
import 'package:random_string/random_string.dart';
import 'package:pract25/sharedPreferences.dart';
import 'package:pract25/database.dart';
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {

  String? username, email, password;
  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  resgister() async{
    if(username!=null && email!=null && password!=null){
      try{
        UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email!, password: password!);
        String id = randomAlphaNumeric(10);
        await SharedPreferenceHelper().saveUserId(id);
        await SharedPreferenceHelper().saveUserName(usernameController.text);
        await SharedPreferenceHelper().saveUserEmail(emailController.text);
        await SharedPreferenceHelper().saveUserImage("https://static.vecteezy.com/system/resources/thumbnails/004/899/680/small/beautiful-blonde-woman-with-makeup-avatar-for-a-beauty-salon-illustration-in-the-cartoon-style-vector.jpg");
        Map<String,dynamic> userInfoMap ={
          "id" : id,
          "name" : usernameController.text,
          "email" : emailController.text,
          "password": passwordController.text,
          "image" : "https://static.vecteezy.com/system/resources/thumbnails/004/899/680/small/beautiful-blonde-woman-with-makeup-avatar-for-a-beauty-salon-illustration-in-the-cartoon-style-vector.jpg"
        };
        await DatabaseMethods().addUserDetails(userInfoMap, id);
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => DashboardPage(),), (route) => false);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                backgroundColor: Colors.green,
                content: Text('Account Created'))
        );
      }on FirebaseException catch(e){
        if(e.code == 'weak-password'){
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  backgroundColor: Colors.red,
                  content: Text('Password must be Strong'))
          );
        }else if(e.code== 'email-already-in-use'){
          ScaffoldMessenger.of(context).showSnackBar(

              SnackBar(
                  backgroundColor: Colors.red,
                  content: Text('Email already exist'))
          );
        }
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    var _width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.blueAccent[100],
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.only(bottom: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: _width,
                  height: 300,
                  decoration: BoxDecoration(
                      image: DecorationImage(image: AssetImage('images/signup.jpg'),fit: BoxFit.cover),
                      borderRadius: BorderRadius.only(bottomRight: Radius.circular(180))
                  ),
                ),
                SizedBox(height: 10,),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text('SignUp',style: TextStyle(color: Colors.white,fontSize: 30,fontWeight: FontWeight.bold),),
                ),
                SizedBox(height: 10,),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text('Username',style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 20),),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0,right: 8.0,top: 8.0),
                  child: Container(
                    padding: EdgeInsets.only(left: 8.0),

                    decoration: BoxDecoration(
                        color: Color.fromARGB(186, 255, 255, 255),
                        borderRadius: BorderRadius.circular(20)
                    ),
                    child: TextFormField(
                      validator: (value){
                        if(value! == null || value!.isEmpty){
                          return "Please enter your name";
                        }
                        return null;
                      },
                      controller: usernameController,
                      decoration: InputDecoration(
                          border: InputBorder.none
                      ),

                    ),
                  ),
                ),
                SizedBox(height: 10,),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text('Email',style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 20),),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0,right: 8.0,top: 8.0),
                  child: Container(
                    padding: EdgeInsets.only(left: 8.0),
                    decoration: BoxDecoration(
                        color: Color.fromARGB(186, 255, 255, 255),
                        borderRadius: BorderRadius.circular(20)
                    ),
                    child: TextFormField(
                      validator: (value){
                        if(value! == null || value!.isEmpty){
                          return "Please enter your email";
                        }
                        return null;
                      },
                      controller: emailController,
                      decoration: InputDecoration(
                          border: InputBorder.none
                      ),

                    ),
                  ),
                ),
                SizedBox(height: 10,),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text('Password',style: TextStyle(color: Colors.white,fontWeight: FontWeight.w400,fontSize: 20),),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0,right: 8.0,top: 8.0),
                  child: Container(
                    padding: EdgeInsets.only(left: 8.0),

                    decoration: BoxDecoration(
                        color: Color.fromARGB(186, 255, 255, 255),
                        borderRadius: BorderRadius.circular(20)
                    ),
                    child: TextFormField(
                      validator: (value){
                        if(value! == null || value!.isEmpty){
                          return "Please enter your password";
                        }
                        return null;
                      },
                      controller: passwordController,
                      decoration: InputDecoration(
                          border: InputBorder.none
                      ),

                    ),
                  ),
                ),
                SizedBox(height: 20,),
                Padding(
                  padding: const EdgeInsets.only(left: 8.0,right: 8.0),
                  child: GestureDetector(
                    onTap: (){
                      if(_formKey.currentState!.validate()){
                        setState(() {
                          username = usernameController.text;
                          email = emailController.text;
                          password = passwordController.text;
                        });
                      }
                      resgister();
                    },
                    child: Container(
                      width: _width,
                      height: 50,
                      decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(20)
                      ),
                      child: Center(child: Text('SIGNUP',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w400,
                              fontSize: 20))),
                    ),
                  ),
                ),
                SizedBox(height: 10,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account?',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                            fontSize: 20)),
                    SizedBox(width: 5,),
                    GestureDetector(
                      onTap: (){
                          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => AdminLogin(),),
                              (route) => false,);
                      },
                      child: Text('Login',
                          style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: 20)
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
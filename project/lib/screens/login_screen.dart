import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'register_screen.dart';
import 'role_selection_screen.dart';
import 'admin_home.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final FirebaseAuth auth = FirebaseAuth.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? emailError;
  String? passwordError;

  bool obscurePassword = true;
  bool isLoading = false;

  // LOGIN FUNCTION
  Future<void> loginUser() async {

    if (isLoading) return;

    setState(() {

      emailError = null;
      passwordError = null;

      if (emailController.text.trim().isEmpty) {
        emailError = "Please enter email";
      } else if (!emailController.text.contains("@")) {
        emailError = "Enter valid email";
      }

      if (passwordController.text.isEmpty) {
        passwordError = "Please enter password";
      }
    });

    if (emailError != null || passwordError != null) {
      return;
    }

    try {

      setState(() {
        isLoading = true;
      });

      // FIREBASE LOGIN
      UserCredential userCredential =
          await auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // GET USER ROLE
      DocumentSnapshot userData =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .get();

      String role = userData['role'];

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login Successful"),
        ),
      );

      // ADMIN LOGIN
      if (role == 'admin') {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminHome(),
          ),
        );

      } else {

        // NORMAL USER
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const RoleSelectionScreen(),
          ),
        );
      }

    } on FirebaseAuthException catch (e) {

      String message = "Login failed";

      if (e.code == 'user-not-found') {
        message = "No user found with this email";
      } else if (e.code == 'wrong-password') {
        message = "Incorrect password";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email";
      } else if (e.code == 'invalid-credential') {
        message = "Invalid email or password";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );

    } finally {

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFF87CEEB),

      body: SafeArea(
        child: SingleChildScrollView(

          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 20,
          ),

          child: Column(
            children: [

              const SizedBox(height: 20),

              Image.asset(
                'assets/images/logo.png',
                height: 220,
                width: 220,

                errorBuilder:
                    (context, error, stackTrace) {

                  return const Icon(
                    Icons.image,
                    size: 120,
                    color: Colors.white,
                  );
                },
              ),

              const Text(
                "Welcome Back",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                "Login and continue your meetings",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.90),
                ),
              ),

              const SizedBox(height: 35),

              Container(

                padding: const EdgeInsets.all(22),

                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),

                child: Column(
                  children: [

                    buildTextField(
                      hintText: "Email Address",
                      icon: Icons.email_outlined,
                      controller: emailController,
                      errorText: emailError,
                    ),

                    const SizedBox(height: 18),

                    buildTextField(
                      hintText: "Password",
                      icon: Icons.lock_outline_rounded,
                      controller: passwordController,
                      obscureText: obscurePassword,
                      errorText: passwordError,

                      suffixIcon: IconButton(
                        onPressed: () {

                          setState(() {
                            obscurePassword =
                                !obscurePassword;
                          });
                        },

                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Align(
                      alignment: Alignment.centerRight,

                      child: TextButton(
                        onPressed: () {},

                        child: const Text(
                          "Forgot Password?",
                          style: TextStyle(
                            color: Color(0xFF1F6FFF),
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // LOGIN BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 58,

                      child: ElevatedButton(

                        onPressed:
                            isLoading ? null : loginUser,

                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFF1F6FFF),

                          elevation: 0,

                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(18),
                          ),
                        ),

                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Login",
                                style: TextStyle(
                                  fontFamily: "Poppins",
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [

                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade400,
                          ),
                        ),

                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                          ),
                          child: Text(
                            "OR",
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        Expanded(
                          child: Divider(
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // GOOGLE BUTTON UI
                    SizedBox(
                      width: double.infinity,
                      height: 58,

                      child: OutlinedButton.icon(

                        onPressed: () {

                          ScaffoldMessenger.of(context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Google Login Coming Soon",
                              ),
                            ),
                          );
                        },

                        icon: const Icon(
                          Icons.g_mobiledata,
                          size: 32,
                          color: Colors.red,
                        ),

                        label: const Text(
                          "Login with Google",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),

                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: Colors.grey.shade300,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // REGISTER LINK
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [

                        const Text(
                          "Not registered yet? ",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),

                        GestureDetector(

                          onTap: () {

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const RegisterScreen(),
                              ),
                            );
                          },

                          child: const Text(
                            "Register",
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F6FFF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField({
    required String hintText,
    required IconData icon,
    required TextEditingController controller,
    bool obscureText = false,
    String? errorText,
    Widget? suffixIcon,
  }) {

    return TextField(

      controller: controller,
      obscureText: obscureText,

      style: const TextStyle(
        fontFamily: "Poppins",
        fontSize: 15,
      ),

      decoration: InputDecoration(

        hintText: hintText,
        errorText: errorText,

        filled: true,
        fillColor: Colors.white,

        prefixIcon: Icon(
          icon,
          color: const Color(0xFF1F6FFF),
        ),

        suffixIcon: suffixIcon,

        contentPadding:
            const EdgeInsets.symmetric(vertical: 20),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
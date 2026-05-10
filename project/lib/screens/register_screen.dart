import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  // REGISTER FUNCTION
  Future<void> validateForm() async {

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (isLoading) return;

    try {

      setState(() {
        isLoading = true;
      });

      // FIREBASE AUTH
      UserCredential userCredential =
          await auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCredential.user!.uid;

      // STORE USER DATA
      await firestore.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': fullNameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'role': 'user',
        'profileImage': '',
        'createdAt': Timestamp.now(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Account Created Successfully"),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );

    } on FirebaseAuthException catch (e) {

      String message = "Registration failed";

      if (e.code == 'email-already-in-use') {
        message = "Email already exists";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email address";
      } else if (e.code == 'weak-password') {
        message = "Password is too weak";
      } else if (e.code == 'operation-not-allowed') {
        message = "Email/Password login is disabled";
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
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF87CEEB),

      body: SafeArea(
        child: SingleChildScrollView(

          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,

          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 20,
          ),

          child: Form(

            key: _formKey,

            child: Column(
              children: [

                const SizedBox(height: 10),

                Image.asset(
                  'assets/images/logo.png',
                  height: 180,
                  width: 180,
                ),

                const Text(
                  "Welcome to MeetSync",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Create your account and start connecting",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: "Poppins",
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.90),
                  ),
                ),

                const SizedBox(height: 30),

                Container(

                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: Colors.white,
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
                        hintText: "Full Name",
                        icon: Icons.person_outline_rounded,
                        controller: fullNameController,
                        validator: (value) {

                          if (value == null ||
                              value.trim().isEmpty) {
                            return "Please enter full name";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      buildTextField(
                        hintText: "Email Address",
                        icon: Icons.email_outlined,
                        controller: emailController,
                        keyboardType:
                            TextInputType.emailAddress,

                        validator: (value) {

                          if (value == null ||
                              value.trim().isEmpty) {
                            return "Please enter email";
                          }

                          if (!value.contains("@")) {
                            return "Enter valid email";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      buildTextField(
                        hintText: "Phone Number",
                        icon: Icons.phone_outlined,
                        controller: phoneController,
                        keyboardType: TextInputType.phone,

                        validator: (value) {

                          if (value == null ||
                              value.trim().isEmpty) {
                            return "Please enter phone number";
                          }

                          if (value.trim().length != 10) {
                            return "Phone number must be 10 digits";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      buildTextField(
                        hintText: "Password",
                        icon: Icons.lock_outline_rounded,
                        controller: passwordController,
                        obscureText: obscurePassword,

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

                        validator: (value) {

                          if (value == null ||
                              value.isEmpty) {
                            return "Please enter password";
                          }

                          if (value.length < 6) {
                            return "Password must be at least 6 characters";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 18),

                      buildTextField(
                        hintText: "Confirm Password",
                        icon: Icons.lock_outline_rounded,
                        controller:
                            confirmPasswordController,

                        obscureText:
                            obscureConfirmPassword,

                        suffixIcon: IconButton(
                          onPressed: () {

                            setState(() {
                              obscureConfirmPassword =
                                  !obscureConfirmPassword;
                            });
                          },

                          icon: Icon(
                            obscureConfirmPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),

                        validator: (value) {

                          if (value !=
                              passwordController.text) {
                            return "Passwords do not match";
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 30),

                      // REGISTER BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 58,

                        child: ElevatedButton(

                          onPressed:
                              isLoading ? null : validateForm,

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
                                  "Create Account",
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

                      const SizedBox(height: 25),

                      // LOGIN LINK
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: [

                          const Text(
                            "Already registered? ",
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
                                      const LoginScreen(),
                                ),
                              );
                            },

                            child: const Text(
                              "Login",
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
      ),
    );
  }

  Widget buildTextField({

    required String hintText,
    required IconData icon,
    required TextEditingController controller,

    bool obscureText = false,
    Widget? suffixIcon,

    TextInputType keyboardType =
        TextInputType.text,

    String? Function(String?)? validator,
  }) {

    return TextFormField(

      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,

      style: const TextStyle(
        fontFamily: "Poppins",
        fontSize: 15,
      ),

      validator: validator,

      decoration: InputDecoration(

        hintText: hintText,

        filled: true,
        fillColor: const Color(0xFFF5F7FA),

        prefixIcon: Icon(
          icon,
          color: const Color(0xFF1F6FFF),
        ),

        suffixIcon: suffixIcon,

        contentPadding:
            const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 15,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFF1F6FFF),
            width: 1.5,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.red,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
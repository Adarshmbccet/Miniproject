import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dashboard_loader.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool isLogin = true;
  bool isLoading = false;

  /// LOGIN / REGISTER
  Future<void> _authenticate() async {

    if (isLoading) return;

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password must be at least 6 characters")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {

      if (isLogin) {

        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

      } else {

        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

      }

      if (!mounted) return;

      /// AFTER LOGIN GO TO DASHBOARD LOADER
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DashboardLoader(),
        ),
      );

    } on FirebaseAuthException catch (e) {

      String message = "Authentication failed";

      switch (e.code) {

        case 'user-not-found':
          message = "User not found";
          break;

        case 'wrong-password':
          message = "Incorrect password";
          break;

        case 'email-already-in-use':
          message = "Email already registered";
          break;

        case 'invalid-email':
          message = "Invalid email address";
          break;

      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

    } finally {

      if (mounted) {
        setState(() => isLoading = false);
      }

    }

  }

  /// RESET PASSWORD
  Future<void> resetPassword() async {

    String email = emailController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter your email first")),
      );
      return;
    }

    try {

      await _auth.sendPasswordResetEmail(email: email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password reset email sent"),
        ),
      );

    } on FirebaseAuthException catch (e) {

      String message = "Reset failed";

      if (e.code == 'user-not-found') {
        message = "No account found with this email";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

    }

  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(isLogin ? "Login" : "Register"),
        centerTitle: true,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [

              /// EMAIL FIELD
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

              /// PASSWORD FIELD
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 10),

              /// FORGOT PASSWORD
              if (isLogin)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: resetPassword,
                    child: const Text("Forgot Password?"),
                  ),
                ),

              const SizedBox(height: 20),

              /// LOGIN / REGISTER BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _authenticate,
                        child: Text(
                          isLogin ? "Login" : "Register",
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
              ),

              const SizedBox(height: 20),

              /// SWITCH LOGIN / REGISTER
              TextButton(
                onPressed: isLoading
                    ? null
                    : () {
                        setState(() {
                          isLogin = !isLogin;
                        });
                      },
                child: Text(
                  isLogin
                      ? "Don't have an account? Register"
                      : "Already have an account? Login",
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
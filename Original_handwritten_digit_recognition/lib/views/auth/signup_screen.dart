import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    void registerUser() async {
      try {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Signup successful')),
        );
        Navigator.pop(context); // Go back to login
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Signup failed: $e')),
        );
      }
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            const SizedBox(height: 80),
            Center(child: Text("HDR", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue.shade900))),
            const SizedBox(height: 30),
            const Center(child: Text("Create New Account", style: TextStyle(fontSize: 18))),
            const SizedBox(height: 20),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email',
            border: OutlineInputBorder()
            )),
            const SizedBox(height: 16),
            TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Password',
            border: OutlineInputBorder()
            )),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: registerUser,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade900, padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('Sign up',style: TextStyle(color: Colors.white),),
            ),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: const [Text("- Or sign up with -")]),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Icon(Icons.g_mobiledata, size: 32),
                Icon(Icons.facebook, size: 32),
                Icon(Icons.alternate_email, size: 32),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

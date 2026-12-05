import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:handwritten_digit_recognition/views/Home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    void loginUser() async {
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login successful')),
          
        );
        Navigator.push(context, MaterialPageRoute(builder: (context) => MainApp(),));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $e')),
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
            const Center(child: Text("Welcome Back", style: TextStyle(fontSize: 18),),),
            const SizedBox(height: 20),
            TextField(controller: emailController, 
            decoration: const InputDecoration(labelText: 'Email',
            border: OutlineInputBorder()
            ),
            
            ),
            const SizedBox(height: 16),
            TextField(controller: passwordController, obscureText: true,
             decoration: const InputDecoration(labelText: 'Password',
              border: OutlineInputBorder()
             )),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: loginUser,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade900, 
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),

              child: const Text('Sign in',
              style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: const [Text("- Or -")]),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                Icon(Icons.g_mobiledata, size: 32),
                Icon(Icons.facebook, size: 32),
                Icon(Icons.alternate_email, size: 32), // Twitter icon
              ],
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) =>  SignupScreen()));
              },
              child: const Text("Don't have an account? Sign up"),
            ),
          ],
        ),
      ),
    );
  }
}

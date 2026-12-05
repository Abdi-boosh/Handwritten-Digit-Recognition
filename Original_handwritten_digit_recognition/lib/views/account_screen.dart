import 'package:flutter/material.dart';
import 'package:handwritten_digit_recognition/views/auth/login_screen.dart';
// <-- Ensure this exists

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            child: Text("OK", style: TextStyle(color: Colors.blue)),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()), // Go back to login
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Account"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.grey[300],
                  child: Icon(Icons.person, size: 32, color: Colors.grey[800]),
                ),
                SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Hussein@gmail.com", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.green, size: 16),
                        SizedBox(width: 4),
                        Text("Green Member", style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  ],
                )
              ],
            ),

            SizedBox(height: 30),

            Text("SETTINGS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
            ListTile(
              title: Text("Preferences"),
              onTap: () {},
            ),
            ListTile(
              title: Text("Security"),
              onTap: () {},
            ),

            Divider(),

            Text("SUPPORT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
            ListTile(
              title: Text("FAQs"),
              onTap: () => _showInfoDialog(
                context,
                "FAQs",
                "Here you'll find answers to frequently asked questions about the app.",
              ),
            ),
            ListTile(
              title: Text("Feedback"),
              onTap: () => _showInfoDialog(
                context,
                "Feedback",
                "We appreciate your feedback! Email us at cabdiraxamaanxazan@.com.",
              ),
            ),

            Divider(),

            Text("LEGAL", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
            ListTile(
              title: Text("Terms of Use"),
              onTap: () => _showInfoDialog(
                context,
                "Terms of Use",
                "These are the terms and conditions of using this application.",
              ),
            ),
            ListTile(
              title: Text("Privacy Policy"),
              onTap: () => _showInfoDialog(
                context,
                "Privacy Policy",
                "We value your privacy. Your data is protected and never shared.",
              ),
            ),

            SizedBox(height: 30),

            ElevatedButton(
              onPressed: () => _logout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                side: BorderSide(color: Colors.green),
                minimumSize: Size(double.infinity, 50),
              ),
              child: Text("LOG OUT", style: TextStyle(color: Colors.green)),
            ),

            SizedBox(height: 12),

            Center(
              child: TextButton(
                onPressed: () {},
                child: Text("Delete Account", style: TextStyle(color: Colors.red)),
              ),
            )
          ],
        ),
      ),
    );
  }
}

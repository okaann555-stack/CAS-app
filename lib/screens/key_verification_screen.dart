import 'package:flutter/material.dart';
import 'dashboards/admin_dashboard.dart';
import 'dashboards/student_dashboard.dart';

class KeyVerificationScreen extends StatefulWidget {
  final String role;
  const KeyVerificationScreen({super.key, required this.role});

  @override
  State<KeyVerificationScreen> createState() => _KeyVerificationScreenState();
}

class _KeyVerificationScreenState extends State<KeyVerificationScreen> {
  final keyController = TextEditingController();
  bool loading = false;

  final adminKey = "ADMIN123";       // Change your Admin Key here
  final studentKey = "STUDENT123";   // Change your Student Key here

  void verifyKey() async {
    setState(() => loading = true);

    bool correct = false;
    if (widget.role == 'admin' && keyController.text == adminKey) {
      correct = true;
    } else if (widget.role == 'student' && keyController.text == studentKey) {
      correct = true;
    }

    if (correct) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (_) => widget.role == 'admin'
                ? AdminDashboard()
                : StudentDashboard()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Incorrect Key!")));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Enter ${widget.role.toUpperCase()} Key")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: keyController,
                decoration: InputDecoration(
                    labelText: "${widget.role.toUpperCase()} Key"),
                obscureText: true,
              ),
              SizedBox(height: 20),
              loading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: verifyKey, child: Text("Submit")),
            ],
          ),
        ),
      ),
    );
  }
}
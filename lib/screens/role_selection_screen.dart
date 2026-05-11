// lib/screens/role_selection_screen.dart

import 'package:flutter/material.dart';
import 'key_verification_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void goToKeyVerification(BuildContext context, String role) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KeyVerificationScreen(role: role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Select Your Role"),
        centerTitle: true,
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              const Text(
                "Choose Role",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 40),

              GestureDetector(
                onTap: () => goToKeyVerification(context, "student"),

                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),

                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue),
                  ),

                  child: Row(
                    children: const [

                      Icon(
                        Icons.school,
                        color: Colors.blue,
                        size: 40,
                      ),

                      SizedBox(width: 20),

                      Text(
                        "Student",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),

                      Spacer(),

                      Icon(Icons.arrow_forward_ios, color: Colors.white70)

                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              GestureDetector(
                onTap: () => goToKeyVerification(context, "admin"),

                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),

                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red),
                  ),

                  child: Row(
                    children: const [

                      Icon(
                        Icons.admin_panel_settings,
                        color: Colors.red,
                        size: 40,
                      ),

                      SizedBox(width: 20),

                      Text(
                        "Admin",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),

                      Spacer(),

                      Icon(Icons.arrow_forward_ios, color: Colors.white70)

                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("notifications"),
      ),
      body: const Center(
        child: Text(
          "notifications will appear here",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
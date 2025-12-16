import 'package:flutter/material.dart';

class DashboardUser extends StatelessWidget {
  const DashboardUser({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Espace Utilisateur"),
        backgroundColor: Colors.deepPurple,
      ),
      body: const Center(
        child: Text("Réserver des événements", style: TextStyle(fontSize: 22)),
      ),
    );
  }
}

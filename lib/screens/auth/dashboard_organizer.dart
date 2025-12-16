import 'package:flutter/material.dart';

class DashboardOrganizer extends StatelessWidget {
  const DashboardOrganizer({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Espace Organisateur"),
        backgroundColor: Colors.deepPurple,
      ),
      body: const Center(
        child: Text("Créer des événements", style: TextStyle(fontSize: 22)),
      ),
    );
  }
}

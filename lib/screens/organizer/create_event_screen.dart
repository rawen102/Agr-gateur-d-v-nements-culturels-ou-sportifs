// lib/screens/events/create_event_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../event/event_list_screen.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _desc = TextEditingController();
  final TextEditingController _location = TextEditingController();
  final TextEditingController _places = TextEditingController();

  DateTime _date = DateTime.now();
  String _category = 'Concert';
  final List<String> categories = ['Concert', 'Sport', 'Théâtre', 'Exposition', 'Festival'];
  bool _isLoading = false;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _location.dispose();
    _places.dispose();
    super.dispose();
  }

  Future<void> _publishEvent() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vous devez être connecté pour créer un événement")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('events').add({
        'title': _title.text,
        'description': _desc.text,
        'category': _category,
        'location': _location.text,
        'totalPlaces': int.parse(_places.text),
        'availablePlaces': int.parse(_places.text),
        'date': Timestamp.fromDate(_date),
        'organizerId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Événement créé avec succès !")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EventListScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la création : $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Créer un événement")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: "Titre"),
                validator: (v) => v!.isEmpty ? "Veuillez entrer un titre" : null,
              ),
              TextFormField(
                controller: _desc,
                decoration: const InputDecoration(labelText: "Description"),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? "Veuillez entrer une description" : null,
              ),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: "Catégorie"),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
              ),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(labelText: "Lieu"),
                validator: (v) => v!.isEmpty ? "Veuillez entrer un lieu" : null,
              ),
              TextFormField(
                controller: _places,
                decoration: const InputDecoration(labelText: "Nombre de places"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Veuillez entrer un nombre de places" : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text("Date : ${_date.toLocal().toString().split(' ')[0]}"),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                  );
                  if (d != null) {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_date),
                    );
                    if (t != null) {
                      setState(() => _date = DateTime(d.year, d.month, d.day, t.hour, t.minute));
                    }
                  }
                },
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _publishEvent,
                      child: const Text("Publier l'événement"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

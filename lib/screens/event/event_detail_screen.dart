import 'package:flutter/material.dart';
import '../../models/event.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EventDetailScreen extends StatelessWidget {
  final Event event;
  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: Text(event.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.category, style: const TextStyle(fontSize: 18, color: Colors.deepPurple)),
            const SizedBox(height: 10),
            Text(event.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            Text("Date : ${event.date.toLocal().toString().split(' ')[0]} à ${event.date.toLocal().toString().split(' ')[1].substring(0, 5)}"),
            Text("Lieu : ${event.location}"),
            Text("Places disponibles : ${event.availablePlaces} / ${event.totalPlaces}"),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                onPressed: event.availablePlaces <= 0
                    ? null
                    : () async {
                        // Réservation simple
                        await FirebaseFirestore.instance.collection('reservations').add({
                          'eventId': event.id,
                          'userId': userId,
                          'eventTitle': event.title,
                          'reservedAt': FieldValue.serverTimestamp(),
                        });
                        // Réduire les places disponibles
                        await FirebaseFirestore.instance.collection('events').doc(event.id).update({
                          'availablePlaces': FieldValue.increment(-1),
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Réservation confirmée !")),
                        );
                      },
                child: Text(
                  event.availablePlaces <= 0 ? "Complet" : "Réserver ma place",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
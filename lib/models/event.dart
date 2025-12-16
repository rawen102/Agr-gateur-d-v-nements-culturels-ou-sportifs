// lib/models/event.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final DateTime date;
  final int totalPlaces;
  final int availablePlaces;
  final String organizerId;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.date,
    required this.totalPlaces,
    required this.availablePlaces,
    required this.organizerId,
  });

  factory Event.fromMap(String id, Map<String, dynamic> data) {
    return Event(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      location: data['location'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      totalPlaces: data['totalPlaces'] ?? 0,
      availablePlaces: data['availablePlaces'] ?? 0,
      organizerId: data['organizerId'] ?? '',
    );
  }
}

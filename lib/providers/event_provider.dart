// lib/providers/event_provider.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event.dart';

class EventProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Event> _events = [];
  List<Event> _filteredEvents = [];
  bool _isLoading = false;

  List<Event> get events => _filteredEvents;
  bool get isLoading => _isLoading;

  // Charger tous les événements à venir
  Future<void> fetchEvents() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('events')
          .where('date', isGreaterThanOrEqualTo: Timestamp.now())
          .orderBy('date', descending: false)
          .get();

      _events = snapshot.docs
          .map((doc) => Event.fromMap(doc.id, doc.data()))
          .toList();
      _filteredEvents = List.from(_events);
    } catch (e) {
      debugPrint("Erreur fetchEvents : $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  // Filtrer par catégorie
  void filterByCategory(String category) {
    if (category == 'Tous' || category.isEmpty) {
      _filteredEvents = List.from(_events);
    } else {
      _filteredEvents = _events.where((e) => e.category == category).toList();
    }
    notifyListeners();
  }

  // Filtrer par recherche texte (titre ou lieu)
  void search(String query) {
    if (query.isEmpty) {
      _filteredEvents = List.from(_events);
    } else {
      final lowerQuery = query.toLowerCase();
      _filteredEvents = _events.where((e) =>
          e.title.toLowerCase().contains(lowerQuery) ||
          e.location.toLowerCase().contains(lowerQuery)).toList();
    }
    notifyListeners();
  }

  // Récupérer un événement par ID
  Future<Event?> getEventById(String id) async {
    try {
      final doc = await _firestore.collection('events').doc(id).get();
      if (doc.exists) {
        return Event.fromMap(doc.id, doc.data()!);
      }
    } catch (e) {
      debugPrint("Erreur getEventById : $e");
    }
    return null;
  }

  // Réservation (mise à jour des places disponibles)
  Future<bool> reservePlace(String eventId) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'availablePlaces': FieldValue.increment(-1),
      });
      await fetchEvents(); // rafraîchir la liste
      return true;
    } catch (e) {
      debugPrint("Erreur réservation : $e");
      return false;
    }
  }
}
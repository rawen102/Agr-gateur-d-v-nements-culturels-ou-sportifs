import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? get user => _auth.currentUser;

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    notifyListeners();
  }

  // lib/providers/auth_provider.dart → fonction register CORRIGÉE

Future<void> register(String email, String password, String name, bool isOrganizer) async {
  try {
    // 1. Créer l'utilisateur dans Firebase Auth
    UserCredential cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // 2. AJOUTER LES INFOS DANS FIRESTORE (c’est ÇA qui manquait !)
    await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email.trim(),
      'isOrganizer': isOrganizer,           // OBLIGATOIRE POUR LES RÔLES
      'createdAt': FieldValue.serverTimestamp(),
      'photoUrl': '', // optionnel
    });

    // 3. Mettre à jour le displayName dans Auth (pour l’affichage)
    await cred.user!.updateDisplayName(name);

    notifyListeners();
  } on FirebaseAuthException catch (e) {
    throw e.message ?? "Erreur d’inscription";
  }
}

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

 // Dans le même fichier auth_provider.dart
Future<bool> isOrganizer() async {
  final user = _auth.currentUser;
  if (user == null) return false;

  try {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!doc.exists) return false;
    return doc.data()?['isOrganizer'] == true;
  } catch (e) {
    return false;
  }
}
}
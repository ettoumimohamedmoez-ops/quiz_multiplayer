import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

class FirestoreService {
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static Future<String> saveQuiz(
    String titre,
    List<Map<String, dynamic>> questions,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception('Vous devez être connecté avec un compte animateur.');
    }

    final document = await db.collection('quiz').add({
      'auteur': user.uid,
      'titre': titre,
      'questions': questions,
      'dateCreation': FieldValue.serverTimestamp(),
    });

    return document.id;
  }
  static Future<String> createPartie(String quizId) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null || user.isAnonymous) {
    throw Exception('Compte animateur requis.');
  }

  String pin;
  bool exists;

  do {
    pin = (100000 + Random.secure().nextInt(900000)).toString();

    final document = await db.collection('parties').doc(pin).get();
    exists = document.exists;
  } while (exists);

  await db.collection('parties').doc(pin).set({
    'quizId': quizId,
    'animateur': user.uid,
    'etat': 'attente',
    'indexQuestion': 0,
    'questionCourante': null,
    'debutQuestion': null,
    'bonneReponse': null,
  });

  return pin;
}
}
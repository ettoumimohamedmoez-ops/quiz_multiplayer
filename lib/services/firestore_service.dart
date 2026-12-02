import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';

class FirestoreService {
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static Future<String> saveQuiz(
    String titre,
    String description,
    List<Map<String, dynamic>> questions,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception(
        'Vous devez être connecté avec un compte animateur.',
      );
    }

    final document = await db.collection('quiz').add({
      'auteur': user.uid,
      'titre': titre,
      'description': description,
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

  static Future<void> joinPartie(
    String pin,
    String pseudo,
  ) async {
    final code = pin.trim();
    final nom = pseudo.trim();

    if (code.length != 6 || int.tryParse(code) == null) {
      throw Exception('PIN invalide.');
    }

    if (nom.length < 2 || nom.length > 20) {
      throw Exception(
        'Le pseudo doit contenir entre 2 et 20 caractères.',
      );
    }

    User? user = FirebaseAuth.instance.currentUser;

    if (user == null || !user.isAnonymous) {
      final result = await FirebaseAuth.instance.signInAnonymously();
      user = result.user;
    }

    if (user == null) {
      throw Exception('Impossible de connecter le joueur.');
    }

    final partieRef = db.collection('parties').doc(code);
    final partie = await partieRef.get();

    if (!partie.exists) {
      throw Exception('PIN incorrect : partie introuvable.');
    }

    if (partie.data()?['etat'] != 'attente') {
      throw Exception('Cette partie a déjà commencé.');
    }

    final joueurRef = partieRef.collection('joueurs').doc(user.uid);
    final joueurExistant = await joueurRef.get();

    if (joueurExistant.exists) return;

    await joueurRef.set({
      'uid': user.uid,
      'pseudo': nom,
      'dateConnexion': FieldValue.serverTimestamp(),
    });
  }

  static Future<List<Map<String, dynamic>>> getQuizQuestions(
    String quizId,
  ) async {
    final quiz = await db.collection('quiz').doc(quizId).get();

    if (!quiz.exists) {
      throw Exception('Quiz introuvable.');
    }

    final data = quiz.data()!;
    final questions = data['questions'];

    if (questions == null || questions is! List || questions.isEmpty) {
      throw Exception('Ce quiz ne contient aucune question.');
    }

    return questions
        .map((q) => Map<String, dynamic>.from(q as Map))
        .toList();
  }

  static Future<void> commencerPartie(String pin) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception('Compte animateur requis.');
    }

    final partieRef = db.collection('parties').doc(pin);
    final partie = await partieRef.get();

    if (!partie.exists) {
      throw Exception('Partie introuvable.');
    }

    final data = partie.data()!;

    if (data['animateur'] != user.uid) {
      throw Exception('Seul l’animateur peut commencer la partie.');
    }

    if (data['etat'] != 'attente') {
      throw Exception('Cette partie a déjà commencé.');
    }

    final questions = await getQuizQuestions(data['quizId']);

    final premiereQuestion = questions[0];

    await partieRef.update({
      'etat': 'en_cours',
      'indexQuestion': 0,
      'questionCourante': {
        'question': premiereQuestion['question'],
        'choix': premiereQuestion['choix'],
        'duree': premiereQuestion['duree'] ?? 20,
      },
      'debutQuestion': FieldValue.serverTimestamp(),
      'dateDebut': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> questionSuivante(String pin) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception('Compte animateur requis.');
    }

    final partieRef = db.collection('parties').doc(pin);
    final partie = await partieRef.get();

    if (!partie.exists) {
      throw Exception('Partie introuvable.');
    }

    final data = partie.data()!;

    if (data['animateur'] != user.uid) {
      throw Exception('Action réservée à l’animateur.');
    }

    if (data['etat'] != 'en_cours') {
      throw Exception('La partie n’est pas en cours.');
    }

    final questions = await getQuizQuestions(data['quizId']);

    final prochainIndex = (data['indexQuestion'] as int) + 1;

    if (prochainIndex >= questions.length) {
      await partieRef.update({
        'etat': 'terminee',
        'questionCourante': null,
      });
      return;
    }

    final question = questions[prochainIndex];

    await partieRef.update({
      'indexQuestion': prochainIndex,
      'questionCourante': {
        'question': question['question'],
        'choix': question['choix'],
        'duree': question['duree'] ?? 20,
      },
      'debutQuestion': FieldValue.serverTimestamp(),
    });
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firestore_service.dart';
import 'home_page.dart';
import 'quiz_editor_page.dart';
import 'salle_attente_page.dart';

class QuizSelectionPage extends StatefulWidget {
  const QuizSelectionPage({super.key});

  @override
  State<QuizSelectionPage> createState() =>
      _QuizSelectionPageState();
}

class _QuizSelectionPageState extends State<QuizSelectionPage> {
  String? selectedQuizId;

  static const Color purple = Color(0xFF9D00FF);
  static const Color dark = Color(0xFF100020);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.35),
            radius: 1.1,
            colors: [
              Color(0xFF430078),
              Color(0xFF19002F),
              dark,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -80,
                left: -70,
                child: HomePage.glowCircle(220),
              ),
              Positioned(
                bottom: -80,
                right: -70,
                child: HomePage.glowCircle(200),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Center(
                      child: Icon(
                        Icons.emoji_events_rounded,
                        color: Color(0xFFFFB900),
                        size: 75,
                        shadows: [
                          Shadow(
                            color: Colors.orange,
                            blurRadius: 30,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Center(
                      child: Text(
                        'Mes Quiz',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                          shadows: [
                            Shadow(
                              color: purple,
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text(
                        'Choisis un quiz pour commencer !',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 35),
                    const Text(
                      'MES QUIZ',
                      style: TextStyle(
                        color: Color(0xFFE58BFF),
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 15),
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('quiz')
                          .where(
                            'auteur',
                            isEqualTo:
                                FirebaseAuth.instance.currentUser!.uid,
                          )
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFDA5CFF),
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return const Text(
                            'Erreur lors du chargement des quiz',
                            style: TextStyle(color: Colors.white),
                          );
                        }

                        if (!snapshot.hasData ||
                            snapshot.data!.docs.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              color: const Color(0xFF210038)
                                  .withOpacity(0.85),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: purple.withOpacity(0.6),
                              ),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.quiz_rounded,
                                  color: Color(0xFFDA5CFF),
                                  size: 50,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Aucun quiz disponible',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 7),
                                Text(
                                  'Tes quiz apparaîtront ici.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: snapshot.data!.docs.map((doc) {
                            final quiz = doc.data();
                            final description =
                                quiz['description']?.toString() ?? '';

                            return InkWell(
                              onTap: () {
                                setState(() {
                                  selectedQuizId = doc.id;
                                });
                              },
                              borderRadius: BorderRadius.circular(22),
                              child: Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 15),
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF210038)
                                      .withOpacity(0.85),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: selectedQuizId == doc.id
                                        ? const Color(0xFFE58BFF)
                                        : purple.withOpacity(0.6),
                                    width: selectedQuizId == doc.id
                                        ? 2.5
                                        : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.quiz_rounded,
                                      color: Color(0xFFDA5CFF),
                                      size: 40,
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            quiz['titre'] ?? 'Sans titre',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (description.isNotEmpty) ...[
                                            const SizedBox(height: 5),
                                            Text(
                                              description,
                                              maxLines: 2,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 6),
                                          Text(
                                            '${(quiz['questions'] as List?)?.length ?? 0} questions',
                                            style: const TextStyle(
                                              color: Colors.white60,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 25),
                    HomePage.actionButton(
                      context,
                      title: 'Importer PDF +',
                      icon: Icons.picture_as_pdf_rounded,
                      filled: true,
                      onTap: () => HomePage().showMessage(
                        context,
                        'Importation PDF bientôt disponible',
                      ),
                    ),
                    const SizedBox(height: 18),
                    HomePage.actionButton(
                      context,
                      title: 'Créer un quiz',
                      icon: Icons.add_circle_outline_rounded,
                      filled: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const QuizEditorPage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    HomePage.actionButton(
                      context,
                      title: 'Générer avec IA',
                      icon: Icons.auto_awesome,
                      filled: false,
                      onTap: () => HomePage().showMessage(
                        context,
                        'Génération des quiz avec IA bientôt disponible',
                      ),
                    ),
                    const SizedBox(height: 18),
                    HomePage.actionButton(
                      context,
                      title: 'Salle d’attente',
                      icon: Icons.groups_rounded,
                      filled: false,
                      onTap: () => HomePage().showMessage(
                        context,
                        'Crée une partie pour accéder à la salle d’attente',
                      ),
                    ),
                    const SizedBox(height: 18),
                    HomePage.actionButton(
                      context,
                      title: 'Commencer',
                      icon: Icons.play_arrow_rounded,
                      filled: true,
                      onTap: () async {
                        if (selectedQuizId == null) {
                          HomePage().showMessage(
                            context,
                            'Choisis un quiz avant de commencer !',
                          );
                          return;
                        }

                        try {
                          final pin =
                              await FirestoreService.createPartie(
                            selectedQuizId!,
                          );

                          if (!context.mounted) return;

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  SalleAttentePage(pin: pin),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Erreur : $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
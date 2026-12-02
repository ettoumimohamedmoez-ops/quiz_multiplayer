import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class JeuJoueurPage extends StatefulWidget {
  final String pin;
  final String pseudo;

  const JeuJoueurPage({
    super.key,
    required this.pin,
    required this.pseudo,
  });

  @override
  State<JeuJoueurPage> createState() => _JeuJoueurPageState();
}

class _JeuJoueurPageState extends State<JeuJoueurPage> {
  int? selectedAnswer;
  bool sending = false;
  int? lastQuestionIndex;

  final Color violet = const Color(0xFF9B5CFF);
  final Color gold = const Color(0xFFFFC857);
  final Color background = const Color(0xFF10091F);
  final Color cardColor = const Color(0xFF24163D);

  Future<void> envoyerReponse(int index, int questionIndex) async {
    if (sending || selectedAnswer != null) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() {
      sending = true;
      selectedAnswer = index;
    });

    try {
      final ref = FirebaseFirestore.instance
          .collection('parties')
          .doc(widget.pin)
          .collection('reponses')
          .doc('${user.uid}_$questionIndex');

      final existing = await ref.get();

      if (existing.exists) {
        return;
      }

      await ref.set({
        'uid': user.uid,
        'pseudo': widget.pseudo,
        'indexReponse': index,
        'indexQuestion': questionIndex,
        'dateReponse': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          selectedAnswer = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de l’envoi de la réponse'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          sending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('parties')
              .doc(widget.pin)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Erreur de connexion',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final data =
                snapshot.data!.data() as Map<String, dynamic>;

            final etat = data['etat'];
            final question = data['questionCourante'];
            final questionIndex = data['indexQuestion'] ?? 0;

            if (lastQuestionIndex != questionIndex) {
              lastQuestionIndex = questionIndex;
              selectedAnswer = null;
            }

            if (etat == 'terminee') {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.emoji_events,
                      color: Color(0xFFFFC857),
                      size: 80,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Partie terminée !',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (etat != 'en_cours' || question == null) {
              return const Center(
                child: Text(
                  'En attente de l’animateur...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              );
            }

            final String questionText =
                question['question'] ?? '';

            final List choix =
                question['choix'] ?? [];

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'QUIZ MULTIJOUEUR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.pseudo,
                          style: TextStyle(
                            color: gold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Text(
                    'Question ${questionIndex + 1}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: violet,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: violet.withOpacity(0.5),
                      ),
                    ),
                    child: Text(
                      questionText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Expanded(
                    child: GridView.builder(
                      physics:
                          const NeverScrollableScrollPhysics(),
                      itemCount: 4,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.35,
                      ),
                      itemBuilder: (context, index) {
                        final bool selected =
                            selectedAnswer == index;

                        return InkWell(
                          borderRadius:
                              BorderRadius.circular(18),
                          onTap: selectedAnswer != null ||
                                  sending ||
                                  index >= choix.length
                              ? null
                              : () => envoyerReponse(
                                    index,
                                    questionIndex,
                                  ),
                          child: AnimatedContainer(
                            duration:
                                const Duration(milliseconds: 200),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? violet.withOpacity(0.35)
                                  : cardColor,
                              borderRadius:
                                  BorderRadius.circular(18),
                              border: Border.all(
                                color: selected
                                    ? gold
                                    : violet.withOpacity(0.6),
                                width: selected ? 2.5 : 1.2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              children: [
                                Text(
                                  String.fromCharCode(65 + index),
                                  style: TextStyle(
                                    color: gold,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  index < choix.length
                                      ? choix[index].toString()
                                      : '',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    selectedAnswer == null
                        ? 'Choisissez votre réponse'
                        : 'Réponse envoyée ! En attente...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: selectedAnswer == null
                          ? Colors.white70
                          : gold,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'jeu_joueur_page.dart';

class AttenteJoueurPage extends StatelessWidget {
  final String pin;
  final String pseudo;

  const AttenteJoueurPage({
    super.key,
    required this.pin,
    required this.pseudo,
  });

  static const Color violet = Color(0xFF9B5CFF);
  static const Color gold = Color(0xFFFFC857);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('parties')
          .doc(pin)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            backgroundColor: Color(0xFF10091F),
            body: Center(
              child: Text(
                'Une erreur est survenue.',
                style: TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: Color(0xFF10091F),
            body: Center(
              child: CircularProgressIndicator(color: violet),
            ),
          );
        }

        if (!snapshot.data!.exists) {
          return const Scaffold(
            backgroundColor: Color(0xFF10091F),
            body: Center(
              child: Text(
                'Partie introuvable.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        final data = snapshot.data!.data()!;
        final etat = data['etat'] ?? 'attente';

        if (etat == 'en_cours') {
          return JeuJoueurPage(
            pin: pin,
            pseudo: pseudo,
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFF10091F),
          appBar: AppBar(
            backgroundColor: const Color(0xFF10091F),
            elevation: 0,
            title: const Text(
              'Salle d’attente',
              style: TextStyle(color: Colors.white),
            ),
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.2,
                colors: [
                  Color(0xFF352052),
                  Color(0xFF10091F),
                ],
              ),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      color: gold,
                      size: 75,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Bienvenue dans la partie !',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      pseudo,
                      style: const TextStyle(
                        color: violet,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 35),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: const Color(0xFF24163D),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: violet.withOpacity(0.6),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'PIN DE LA PARTIE',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            pin,
                            style: const TextStyle(
                              color: gold,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),
                    const Icon(
                      Icons.hourglass_top,
                      color: gold,
                      size: 38,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'En attente de l’animateur...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Reste connecté et prépare-toi !',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import '../services/firestore_service.dart';

class SalleAttentePage extends StatelessWidget {
  final String pin;

  const SalleAttentePage({
    super.key,
    required this.pin,
  });

  static const Color violet = Color(0xFF9B5CFF);
  static const Color gold = Color(0xFFFFC857);

  Future<void> commencer(BuildContext context) async {
    try {
      await FirestoreService.commencerPartie(pin);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La partie a commencé !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10091F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10091F),
        elevation: 0,
        title: const Text(
          'Salle d’attente',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.4,
            colors: [
              Color(0xFF35205C),
              Color(0xFF10091F),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(
                Icons.groups_rounded,
                color: violet,
                size: 65,
              ),
              const SizedBox(height: 15),
              const Text(
                'En attente des joueurs',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF24163D),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: violet),
                ),
                child: Column(
                  children: [
                    const Text(
                      'CODE DE LA PARTIE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          pin,
                          style: const TextStyle(
                            color: gold,
                            fontSize: 35,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 7,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: pin),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Code copié !'),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.copy,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirestoreService.db
                    .collection('parties')
                    .doc(pin)
                    .collection('joueurs')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Expanded(
                      child: Center(
                        child: Text(
                          'Erreur de chargement des joueurs',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: violet,
                        ),
                      ),
                    );
                  }

                  final joueurs = snapshot.data?.docs ?? [];

                  return Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.people,
                              color: gold,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Joueurs connectés (${joueurs.length})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Expanded(
                          child: joueurs.isEmpty
                              ? const Center(
                                  child: Text(
                                    'En attente du premier joueur...',
                                    style: TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: joueurs.length,
                                  itemBuilder: (context, index) {
                                    final joueur =
                                        joueurs[index].data();

                                    return Container(
                                      margin: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      padding: const EdgeInsets.all(15),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF24163D),
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        children: [
                                          const CircleAvatar(
                                            backgroundColor: violet,
                                            child: Icon(
                                              Icons.person,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              joueur['pseudo'] ?? 'Joueur',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.check_circle,
                                            color: Colors.green,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: 15),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton.icon(
                            onPressed: joueurs.isEmpty
                                ? null
                                : () => commencer(context),
                            icon: const Icon(
                              Icons.play_arrow_rounded,
                              size: 28,
                            ),
                            label: const Text(
                              'COMMENCER LA PARTIE',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: gold,
                              foregroundColor: const Color(0xFF10091F),
                              disabledBackgroundColor: Colors.grey,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
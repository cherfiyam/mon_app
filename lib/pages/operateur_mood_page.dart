import 'package:flutter/material.dart';

import '../app_data.dart';
import 'operateur_peinture_checklist_poste_page.dart';

class OperateurMoodPage extends StatelessWidget {
  final Map<String, dynamic> operateur;
  final String poste;
  final String conditionMachine;

  const OperateurMoodPage({
    super.key,
    required this.operateur,
    required this.poste,
    required this.conditionMachine,
  });

  void enregistrerHumeur(BuildContext context, String humeur) {
    final matricule = (operateur['matricule'] ?? '').toString();

    AppData.moods[matricule] = humeur;
    AppData.humeurSelectionnee = humeur;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OperateurPeintureChecklistPostePage(
          employeeName: matricule,
          poste: poste,
          conditionMachine: conditionMachine,
        ),
      ),
    );
  }

  Widget moodBox({
    required BuildContext context,
    required String title,
    required String emoji,
    required String subtitle,
    required Color color,
  }) {
    return SizedBox(
      width: 320,
      height: 285,
      child: InkWell(
        onTap: () => enregistrerHumeur(context, title),
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: color, width: 3),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.16),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 96),
                  ),
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matricule = (operateur['matricule'] ?? '').toString();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F8),
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Humeur opérateur',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1150),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Comment vous sentez-vous avant de commencer votre checklist ?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFD71920),
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          Chip(
                            avatar: const Icon(Icons.badge, size: 18),
                            label: Text('Matricule : $matricule'),
                          ),
                          Chip(
                            avatar: const Icon(
                              Icons.precision_manufacturing,
                              size: 18,
                            ),
                            label: Text('Poste : $poste'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 42),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 30,
                  runSpacing: 30,
                  children: [
                    moodBox(
                      context: context,
                      title: 'Positif',
                      emoji: '😊',
                      subtitle: 'Je me sens bien pour commencer.',
                      color: Colors.green,
                    ),
                    moodBox(
                      context: context,
                      title: 'Neutre',
                      emoji: '😐',
                      subtitle: 'État normal, rien à signaler.',
                      color: Colors.orange,
                    ),
                    moodBox(
                      context: context,
                      title: 'Triste',
                      emoji: '🙁',
                      subtitle: 'Fatigue, gêne ou difficulté.',
                      color: Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

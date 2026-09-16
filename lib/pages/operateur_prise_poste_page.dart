import 'package:flutter/material.dart';

import '../app_data.dart';
import 'operateur_peinture_checklist_poste_page.dart';

class OperateurPrisePostePage extends StatelessWidget {
  final Map<String, dynamic> operateur;
  final String poste;
  final String conditionMachine;
  final String humeur;

  const OperateurPrisePostePage({
    super.key,
    required this.operateur,
    required this.poste,
    required this.conditionMachine,
    required this.humeur,
  });

  void continuerVersChecklist(
    BuildContext context,
    String prisePoste,
  ) {
    final matricule = (operateur['matricule'] ?? '').toString();

    AppData.prisePostes[matricule] = prisePoste;
    AppData.prisePosteSelectionnee = prisePoste;

    AppData.historiquePrisesPoste.add({
      'date': DateTime.now().toIso8601String(),
      'matricule': matricule,
      'poste': poste,
      'humeur': humeur,
      'prisePoste': prisePoste,
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OperateurPeintureChecklistPostePage(
          // On transmet le matricule et non le nom/prénom.
          employeeName: matricule,
          poste: poste,
          conditionMachine: conditionMachine,
        ),
      ),
    );
  }

  Widget choixBox({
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
        onTap: () => continuerVersChecklist(context, title),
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
                    style: const TextStyle(fontSize: 92),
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
          'Prise de poste',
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
                        'Comment s’est passée votre prise de poste ?',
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
                          Chip(
                            avatar: const Icon(
                              Icons.mood,
                              size: 18,
                            ),
                            label: Text('Humeur : $humeur'),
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
                    choixBox(
                      context: context,
                      title: 'Positive',
                      emoji: '😊',
                      subtitle: 'Le poste est prêt et rien n’est à signaler.',
                      color: Colors.green,
                    ),
                    choixBox(
                      context: context,
                      title: 'Neutre',
                      emoji: '😐',
                      subtitle: 'La prise de poste est normale.',
                      color: Colors.orange,
                    ),
                    choixBox(
                      context: context,
                      title: 'Négative',
                      emoji: '☹️',
                      subtitle: 'Un problème ou une difficulté est présent.',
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

import 'package:flutter/material.dart';

class OperateurMorningSheetPage extends StatelessWidget {
  final String employeeName;

  const OperateurMorningSheetPage({
    super.key,
    required this.employeeName,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> morningItems = [
      {
        'title': 'Résultats de la veille',
        'content':
            'Production réalisée, incidents constatés et points marquants de la journée précédente.',
      },
      {
        'title': 'Qualité',
        'content':
            'Défauts détectés, conformité et points de vigilance qualité.',
      },
      {
        'title': 'Prévues',
        'content':
            'Prévisions du jour, planning prévu et organisation attendue.',
      },
      {
        'title': 'Objectif du jour',
        'content':
            'Objectif de production, cadence attendue et résultats à atteindre.',
      },
      {
        'title': 'Absentéisme',
        'content':
            'Personnes absentes, impact sur l’équipe et réorganisation éventuelle.',
      },
      {
        'title': 'Information générale',
        'content':
            'Consignes, messages internes, changements ou informations à transmettre.',
      },
      {
        'title': 'Rappel',
        'content':
            'Rappels sécurité, bonnes pratiques et vigilance particulière pour la journée.',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: Text('Feuille matinale - $employeeName'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Feuille matinale',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Informations importantes du début de journée.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                ...morningItems.map(
                  (item) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] ?? '',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item['content'] ?? '',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
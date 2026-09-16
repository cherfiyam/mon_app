import 'package:flutter/material.dart';

import 'soudure_checklist_page.dart';
import 'operateur_peinture_postes_page.dart';

class OperateurChoixLignePage extends StatelessWidget {
  const OperateurChoixLignePage({super.key});

  void ouvrirPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );
  }

  Widget ligneBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 330,
      height: 220,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: color,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: color,
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void soon(BuildContext context, String ligne) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$ligne sera développée après'),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Opérateur - Choix ligne'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Choisir la ligne de production',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'L’opérateur sélectionne sa ligne pour accéder aux checklists.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 45),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 28,
              runSpacing: 28,
              children: [
                ligneBox(
                  title: 'Soudure',
                  subtitle:
                      'Checklist Soudure : robotisé, moyen soudage, aléseuse et EPI.',
                  icon: Icons.precision_manufacturing,
                  color: Colors.blue,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureChecklistPage(),
                  ),
                ),
                ligneBox(
                  title: 'Peinture',
                  subtitle:
                      'Choisir le poste : Presse 1000T, Presse 1800T ou Matière.',
                  icon: Icons.format_paint,
                  color: Colors.purple,
                  onTap: () => ouvrirPage(
                    context,
                    const OperateurPeinturePostesPage(),
                  ),
                ),
                ligneBox(
                  title: 'Assemblage',
                  subtitle: 'Checklist Assemblage à venir.',
                  icon: Icons.construction,
                  color: Colors.green,
                  onTap: () => soon(
                    context,
                    'Assemblage',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
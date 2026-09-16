import 'package:flutter/material.dart';

import 'soudure_checklist_page.dart';
import 'operateur_declarer_anomalie_page.dart';
import 'operateur_peinture_postes_page.dart';

class OperateurLineSelectionPage extends StatelessWidget {
  final String employeeName;

  const OperateurLineSelectionPage({
    super.key,
    required this.employeeName,
  });

  void ouvrirPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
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

  Widget menuBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 340,
      height: 230,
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
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 38,
                backgroundColor: color,
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 38,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text('Opérateur - $employeeName'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Espace Opérateur',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Bienvenue $employeeName. Choisissez une ligne ou une action.',
              textAlign: TextAlign.center,
              style: const TextStyle(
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
                menuBox(
                  title: 'Soudure',
                  subtitle: 'Accéder aux checklists soudure.',
                  icon: Icons.precision_manufacturing,
                  color: Colors.red,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureChecklistPage(),
                  ),
                ),
                menuBox(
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
                menuBox(
                  title: 'Assemblage',
                  subtitle: 'Checklists assemblage à développer.',
                  icon: Icons.construction,
                  color: Colors.green,
                  onTap: () => soon(
                    context,
                    'Assemblage',
                  ),
                ),
                menuBox(
                  title: 'Déclarer anomalie',
                  subtitle: 'Signaler un problème terrain au Leader.',
                  icon: Icons.warning_amber_rounded,
                  color: Colors.orange,
                  onTap: () => ouvrirPage(
                    context,
                    OperateurDeclarerAnomaliePage(
                      employeeName: employeeName,
                    ),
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
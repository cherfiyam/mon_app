import 'package:flutter/material.dart';

import 'peinture_securite_page.dart';
import 'peinture_machine_page.dart';
import 'peinture_matiere_page.dart';

class PeintureChecklistPage extends StatelessWidget {
  const PeintureChecklistPage({super.key});

  void ouvrirPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget checklistBox({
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
            border: Border.all(color: color, width: 2),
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
                radius: 38,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 38),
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
        title: const Text('Checklists Peinture'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Checklists Peinture',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Sélectionner la checklist à réaliser.',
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
                checklistBox(
                  title: 'Sécurité',
                  subtitle:
                      'Contrôle des EPI, sécurité poste et environnement.',
                  icon: Icons.security,
                  color: Colors.green,
                  onTap: () => ouvrirPage(
                    context,
                    const PeintureSecuritePage(),
                  ),
                ),
                checklistBox(
                  title: 'Machine',
                  subtitle:
                      'Contrôle des équipements et moyens de production.',
                  icon: Icons.precision_manufacturing,
                  color: Colors.blue,
                  onTap: () => ouvrirPage(
                    context,
                    const PeintureMachinePage(),
                  ),
                ),
                checklistBox(
                  title: 'Matière',
                  subtitle:
                      'Contrôle peinture, produits et consommables.',
                  icon: Icons.inventory_2,
                  color: Colors.orange,
                  onTap: () => ouvrirPage(
                    context,
                    const PeintureMatierePage(),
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
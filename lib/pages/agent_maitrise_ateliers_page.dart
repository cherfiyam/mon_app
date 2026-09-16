import 'package:flutter/material.dart';

import 'soudure_avant_production_menu_page.dart';
import 'peinture_menu_page.dart';

class AgentMaitriseAteliersPage extends StatelessWidget {
  const AgentMaitriseAteliersPage({super.key});

  void ouvrirPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Widget atelierBox({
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
                  fontSize: 25,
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

  void soon(BuildContext context, String atelier) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$atelier sera développé après'),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Agent de maîtrise - Ateliers'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Choix de l’atelier',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Sélectionner un atelier pour préparer le plan de production et les checklists.',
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
                atelierBox(
                  title: 'Soudure',
                  subtitle: 'Plan production et checklists soudure.',
                  icon: Icons.precision_manufacturing,
                  color: Colors.blue,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureAvantProductionMenuPage(),
                  ),
                ),
                atelierBox(
                  title: 'Peinture',
                  subtitle: 'Plan production et checklists peinture.',
                  icon: Icons.format_paint,
                  color: Colors.purple,
                  onTap: () => ouvrirPage(
                    context,
                    const PeintureMenuPage(),
                  ),
                ),
                atelierBox(
                  title: 'Assemblage',
                  subtitle: 'Plan production et checklists assemblage.',
                  icon: Icons.construction,
                  color: Colors.green,
                  onTap: () => soon(context, 'Assemblage'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
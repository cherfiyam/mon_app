import 'package:flutter/material.dart';
import 'soudure_avant_production_menu_page.dart';


class SoudureCyclePage extends StatelessWidget {
  const SoudureCyclePage({super.key});

  Widget phaseBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 330,
      height: 230,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: color, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 14,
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
              const SizedBox(height: 18),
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

  void pageSoon(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title sera développé dans l’étape suivante'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void ouvrirAvantProduction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SoudureAvantProductionMenuPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Soudure - Ligne C'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Cycle de production - Soudure',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Organisation des données Excel : avant, pendant et après production.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 45),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 26,
              runSpacing: 26,
              children: [
                phaseBox(
                  title: 'Avant production',
                  subtitle:
                      'Plan de production, affectation opérateurs, postes C1 à C9 et objectifs du jour.',
                  icon: Icons.assignment,
                  color: Colors.blue,
                  onTap: () => ouvrirAvantProduction(context),
                ),
                phaseBox(
                  title: 'Pendant production',
                  subtitle:
                      'Checklists soudure : sécurité, pièces, fuites, propreté, problèmes et photos.',
                  icon: Icons.precision_manufacturing,
                  color: Colors.orange,
                  onTap: () => pageSoon(context, 'Pendant production'),
                ),
                phaseBox(
                  title: 'Après production',
                  subtitle:
                      'Résultats, qualité, sécurité, anomalies, accidents et synthèse réunion.',
                  icon: Icons.analytics,
                  color: Colors.green,
                  onTap: () => pageSoon(context, 'Après production'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
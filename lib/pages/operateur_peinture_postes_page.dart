import 'package:flutter/material.dart';

import 'operateur_badge_login_page.dart';

class OperateurPeinturePostesPage extends StatelessWidget {
  const OperateurPeinturePostesPage({super.key});

  void ouvrirConnexion({
    required BuildContext context,
    required String poste,
    required String conditionMachine,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OperateurBadgeLoginPage(
          poste: poste,
          conditionMachine: conditionMachine,
        ),
      ),
    );
  }

  Widget posteBox({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String condition,
    required IconData icon,
    required Color color,
  }) {
    return SizedBox(
      width: 360,
      height: 270,
      child: InkWell(
        onTap: () => ouvrirConnexion(
          context: context,
          poste: title,
          conditionMachine: condition,
        ),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 40),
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
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color),
                ),
                child: Text(
                  condition,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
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
        title: const Text('Opérateur - Choix du poste'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1250),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 44,
                  backgroundColor: Color(0xFFD71920),
                  child: Icon(
                    Icons.precision_manufacturing,
                    color: Colors.white,
                    size: 44,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Choisissez votre poste',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFD71920),
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sélectionnez d’abord le poste que vous allez effectuer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 42),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 28,
                  runSpacing: 28,
                  children: [
                    posteBox(
                      context: context,
                      title: 'Presse 1000T',
                      subtitle: 'Sécurité, machine et matière.',
                      condition: 'Pression < 6 bars',
                      icon: Icons.precision_manufacturing,
                      color: Colors.orange,
                    ),
                    posteBox(
                      context: context,
                      title: 'Presse 1800T',
                      subtitle: 'Sécurité, machine et matière.',
                      condition: 'Pression > 12 bars',
                      icon: Icons.precision_manufacturing,
                      color: Colors.deepOrange,
                    ),
                    posteBox(
                      context: context,
                      title: 'Matière',
                      subtitle: 'Contrôle matière et consommables.',
                      condition: 'Quantité disponible > 20',
                      icon: Icons.inventory_2,
                      color: Colors.brown,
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

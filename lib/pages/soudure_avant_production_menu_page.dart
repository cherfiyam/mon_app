import 'package:flutter/material.dart';

import 'organisation_soudure_page.dart';
import 'soudure_plan_production_page.dart';
import 'soudure_checklist_page.dart';

class SoudureAvantProductionMenuPage extends StatelessWidget {
  const SoudureAvantProductionMenuPage({super.key});

  void ouvrirPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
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

  Widget headerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.black12),
      ),
      child: const Column(
        children: [
          Text(
            'Atelier Soudure',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.red,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Organisation de l’atelier, plan de production et checklists soudure.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Soudure - Atelier'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            headerCard(),
            const SizedBox(height: 45),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 28,
              runSpacing: 28,
              children: [
                menuBox(
                  title: 'Organisation atelier',
                  subtitle:
                      'Affecter les leaders, opérateurs et polyvalents aux postes de soudure.',
                  icon: Icons.account_tree,
                  color: Colors.red,
                  onTap: () => ouvrirPage(
                    context,
                    const OrganisationSoudurePage(),
                  ),
                ),
                menuBox(
                  title: 'Plan Production',
                  subtitle:
                      'Production, effectifs, ordres, horaires, temps d’arrêt et KPI.',
                  icon: Icons.assignment,
                  color: Colors.blue,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudurePlanProductionPage(),
                  ),
                ),
                menuBox(
                  title: 'Checklist Soudure',
                  subtitle:
                      'Checklists fixes et checklists créées par l’Agent de maîtrise.',
                  icon: Icons.fact_check,
                  color: Colors.green,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureChecklistPage(),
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
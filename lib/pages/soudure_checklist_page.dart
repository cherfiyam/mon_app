import 'package:flutter/material.dart';
import '../app_data.dart';

import 'soudure_demarrage_robotise_page.dart';
import 'soudure_moyen_soudage_page.dart';
import 'soudure_demarrage_aleseuse_page.dart';
import 'soudure_anomalies_epi_page.dart';
import 'soudure_condition_physique_page.dart';
import 'operateur_dynamic_checklist_page.dart';

class SoudureChecklistPage extends StatelessWidget {
  const SoudureChecklistPage({super.key});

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
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get checklistsSoudure {
    return AppData.checklistsDynamiques
        .where((c) => c['atelier'] == 'Soudure')
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final dynamiques = checklistsSoudure;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Soudure - Checklists'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Checklists Soudure',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Les checklists fixes et les checklists créées par l’Agent de maîtrise apparaissent ici.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 45),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 28,
              runSpacing: 28,
              children: [
                checklistBox(
                  title: 'Démarrage Robotisé',
                  subtitle: 'Éclairage, air, aspiration, générateurs et robot.',
                  icon: Icons.smart_toy,
                  color: Colors.green,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureDemarrageRobotisePage(),
                  ),
                ),
                checklistBox(
                  title: 'Moyen de Soudage',
                  subtitle: 'Gabarit, fuite d’air, bridage et soudure.',
                  icon: Icons.precision_manufacturing,
                  color: Colors.red,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureMoyenSoudagePage(),
                  ),
                ),
                checklistBox(
                  title: 'Démarrage Aléseuse',
                  subtitle: 'Alimentation, sécurité, outil et réglage.',
                  icon: Icons.build_circle,
                  color: Colors.purple,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureDemarrageAleseusePage(),
                  ),
                ),
                checklistBox(
                  title: 'Anomalies EPI',
                  subtitle: 'Lunettes, gants, chaussures, masque et EPI.',
                  icon: Icons.security,
                  color: Colors.teal,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureAnomaliesEpiPage(),
                  ),
                ),
                checklistBox(
                  title: 'Condition Physique',
                  subtitle: 'Fatigue, douleur et aptitude au poste.',
                  icon: Icons.health_and_safety,
                  color: Colors.orange,
                  onTap: () => ouvrirPage(
                    context,
                    const SoudureConditionPhysiquePage(),
                  ),
                ),

                ...dynamiques.map((checklist) {
                  final elements = List<String>.from(checklist['elements']);

                  return checklistBox(
                    title: checklist['nom'].toString(),
                    subtitle:
                        '${checklist['ligne']} - ${elements.length} éléments',
                    icon: Icons.checklist,
                    color: Colors.indigo,
                    onTap: () => ouvrirPage(
                      context,
                      OperateurDynamicChecklistPage(
                        title: checklist['nom'].toString(),
                        atelier: checklist['atelier'].toString(),
                        ligne: checklist['ligne'].toString(),
                        elements: elements,
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
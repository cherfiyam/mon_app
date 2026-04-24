import 'package:flutter/material.dart';
import '../widgets/action_card.dart';
import 'operateur_checklist_page.dart';
import 'operateur_morning_sheet_page.dart';

class OperateurMorningActivityPage extends StatelessWidget {
  final String employeeName;

  const OperateurMorningActivityPage({
    super.key,
    required this.employeeName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: Text('Activité matinale - $employeeName'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              children: [
                const Text(
                  'Activité matinale',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Choisissez une section pour continuer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 40),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 800;

                    if (isMobile) {
                      return Column(
                        children: [
                          ActionCard(
                            title: 'Contrôle équipements',
                            subtitle:
                                'Vérifier la sécurité, les équipements et les outils utilisés en atelier.',
                            icon: Icons.fact_check,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OperateurChecklistPage(
                                    employeeName: employeeName,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          ActionCard(
                            title: 'Feuille matinale',
                            subtitle:
                                'Consulter les résultats de la veille et les informations du jour.',
                            icon: Icons.assignment,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OperateurMorningSheetPage(
                                    employeeName: employeeName,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(
                          child: ActionCard(
                            title: 'Contrôle équipements',
                            subtitle:
                                'Vérifier la sécurité, les équipements et les outils utilisés en atelier.',
                            icon: Icons.fact_check,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OperateurChecklistPage(
                                    employeeName: employeeName,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: ActionCard(
                            title: 'Feuille matinale',
                            subtitle:
                                'Consulter les résultats de la veille et les informations du jour.',
                            icon: Icons.assignment,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OperateurMorningSheetPage(
                                    employeeName: employeeName,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
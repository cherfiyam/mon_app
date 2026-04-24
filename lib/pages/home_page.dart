import 'package:flutter/material.dart';
import '../widgets/role_card.dart';
import 'leader_choice_page.dart';
import 'manager_choice_page.dart';
import 'operateur_employees_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isMobile = constraints.maxWidth < 1000;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 210,
                        height: 210,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F2),
                          borderRadius: BorderRadius.circular(36),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.image_not_supported,
                              size: 60,
                              color: Colors.black45,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'HY SUBI',
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Bienvenue sur l’application',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Choisissez votre espace pour accéder à votre interface.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 40),
                      if (isMobile)
                        Column(
                          children: [
                            RoleCard(
                              title: 'Opérateur',
                              subtitle: 'Accès direct aux employés de l’usine.',
                              icon: Icons.person,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const OperateurEmployeesPage(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                            RoleCard(
                              title: 'Leader',
                              subtitle:
                                  'Responsable d’équipe, suivi de production et encadrement.',
                              icon: Icons.groups,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const LeaderChoicePage(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                            RoleCard(
                              title: 'Manager',
                              subtitle:
                                  'Gestion globale, calcul, analyse et supervision.',
                              icon: Icons.insert_chart_outlined,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ManagerChoicePage(),
                                  ),
                                );
                              },
                            ),
                          ],
                        )
                      else
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: RoleCard(
                                title: 'Opérateur',
                                subtitle:
                                    'Accès direct aux employés de l’usine.',
                                icon: Icons.person,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const OperateurEmployeesPage(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: RoleCard(
                                title: 'Leader',
                                subtitle:
                                    'Responsable d’équipe, suivi de production et encadrement.',
                                icon: Icons.groups,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const LeaderChoicePage(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: RoleCard(
                                title: 'Manager',
                                subtitle:
                                    'Gestion globale, calcul, analyse et supervision.',
                                icon: Icons.insert_chart_outlined,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ManagerChoicePage(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
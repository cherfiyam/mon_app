import 'package:flutter/material.dart';

import 'leader_choice_page.dart';
import 'manager_login_page.dart';
import 'agent_maitrise_home_page.dart';
import 'operateur_peinture_postes_page.dart';
import 'administrateur_login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void ouvrirPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        title: const Text(
          'Hyoujun Subi',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert,
              color: Colors.black,
            ),
            onSelected: (value) {
              if (value == 'admin') {
                ouvrirPage(
                  context,
                  const AdministrateurLoginPage(),
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'admin',
                child: Row(
                  children: [
                    Icon(
                      Icons.admin_panel_settings,
                      color: Colors.blueGrey,
                    ),
                    SizedBox(width: 10),
                    Text('Administration'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 1000;

          final List<Widget> roles = [
            RoleCard(
              title: 'Opérateur',
              subtitle: 'Choix du poste puis identification',
              icon: Icons.badge,
              onTap: () => ouvrirPage(
                context,
                const OperateurPeinturePostesPage(),
              ),
            ),
            RoleCard(
              title: 'Leader',
              subtitle: 'Responsable d’équipe',
              icon: Icons.groups,
              onTap: () => ouvrirPage(
                context,
                const LeaderChoicePage(),
              ),
            ),
            RoleCard(
              title: 'Manager',
              subtitle: 'Gestion des leaders et décisions',
              icon: Icons.insert_chart_outlined,
              onTap: () => ouvrirPage(
                context,
                const ManagerLoginPage(),
              ),
            ),
            RoleCard(
              title: 'Agent de Maîtrise',
              subtitle:
                  'Gestion des comptes, lignes, postes et checklists',
              icon: Icons.manage_accounts,
              onTap: () => ouvrirPage(
                context,
                const AgentMaitriseHomePage(),
              ),
            ),
          ];

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 1400,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    Center(
                      child: Container(
                        width: 300,
                        height: 220,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(40),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/logo.png',
                            height: 130,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Hyoujun Subi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Bienvenue sur l’application',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Choisissez votre espace pour accéder à votre interface.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 40),
                    if (isMobile)
                      Column(
                        children: [
                          for (int i = 0; i < roles.length; i++) ...[
                            roles[i],
                            if (i != roles.length - 1)
                              const SizedBox(height: 20),
                          ],
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (int i = 0; i < roles.length; i++) ...[
                            Expanded(
                              child: roles[i],
                            ),
                            if (i != roles.length - 1)
                              const SizedBox(width: 24),
                          ],
                        ],
                      ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const RoleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        height: 190,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.black12,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Colors.red,
              child: Icon(
                icon,
                color: Colors.white,
                size: 34,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'manager_leaders_page.dart';
import 'manager_dashboard_page.dart';

class ManagerChoicePage extends StatelessWidget {
  const ManagerChoicePage({super.key});

  Widget managerBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 240,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7F7),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.black12),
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

              const SizedBox(height: 20),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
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
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Espace Manager'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1300),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gestion usine - Yamaha Saint-Quentin',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Gestion des leaders, opérateurs et dashboard usine.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 35),

                Row(
                  children: [
                    /// BOX LEADERS

                    managerBox(
                      title: 'Box Leaders',
                      subtitle:
                          'Gestion des leaders de production et responsables.',
                      icon: Icons.groups,
                      color: Colors.red,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ManagerLeadersPage(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(width: 24),

                    /// BOX OPERATEURS

                    managerBox(
                      title: 'Box Opérateurs',
                      subtitle:
                          'Gestion des opérateurs de production.',
                      icon: Icons.engineering,
                      color: Colors.blueGrey,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ManagerLeadersPage(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(width: 24),

                    /// BOX DASHBOARD

                    managerBox(
                      title: 'Box Dashboard',
                      subtitle:
                          'Accéder au dashboard manager et statistiques.',
                      icon: Icons.dashboard,
                      color: Colors.green,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const ManagerDashboardPage(),
                          ),
                        );
                      },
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
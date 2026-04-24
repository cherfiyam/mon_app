import 'package:flutter/material.dart';
import '../widgets/action_card.dart';
import 'role_login_page.dart';
import 'role_register_page.dart';

class ManagerChoicePage extends StatelessWidget {
  const ManagerChoicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace Manager'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 800;

            if (isMobile) {
              return Column(
                children: [
                  ActionCard(
                    title: 'Se connecter',
                    subtitle: 'Accéder avec identifiant et mot de passe.',
                    icon: Icons.login,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const RoleLoginPage(roleName: 'Manager'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  ActionCard(
                    title: 'Créer un compte',
                    subtitle: 'Créer votre compte manager.',
                    icon: Icons.person_add_alt_1,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const RoleRegisterPage(roleName: 'Manager'),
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
                    title: 'Se connecter',
                    subtitle: 'Accéder avec identifiant et mot de passe.',
                    icon: Icons.login,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const RoleLoginPage(roleName: 'Manager'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: ActionCard(
                    title: 'Créer un compte',
                    subtitle: 'Créer votre compte manager.',
                    icon: Icons.person_add_alt_1,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const RoleRegisterPage(roleName: 'Manager'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
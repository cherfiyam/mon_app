import 'package:flutter/material.dart';

import 'agent_maitrise_home_page.dart';
import 'agent_maitrise_historique_checklists_page.dart';

class AdministrateurHomePage extends StatelessWidget {
  final Map<String, dynamic> administrateur;

  const AdministrateurHomePage({
    super.key,
    required this.administrateur,
  });

  void ouvrirPage(
    BuildContext context,
    Widget page,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );
  }

  void afficherFonctionProchaine(
    BuildContext context,
    String fonctionnalite,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$fonctionnalite sera développée dans la prochaine étape.',
        ),
        backgroundColor: Colors.blueGrey,
      ),
    );
  }

  void seDeconnecter(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Déconnexion',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Voulez-vous quitter l’espace administrateur ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget adminBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 290,
      height: 215,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: color,
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 37,
                backgroundColor: color,
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 36,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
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
      ),
    );
  }

  Widget informationBox({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withOpacity(0.60),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color,
            child: Icon(
              icon,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prenom =
        (administrateur['prenom'] ?? '').toString();

    final nom =
        (administrateur['nom'] ?? '').toString();

    final identifiant =
        (administrateur['identifiant'] ?? '').toString();

    final nomComplet = '$prenom $nom'.trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Administration Hyoujun Subi',
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: () => seDeconnecter(context),
            icon: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1350,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 49,
                  backgroundColor: Colors.blueGrey,
                  child: Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 51,
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  nomComplet.isEmpty
                      ? 'Espace administrateur'
                      : 'Bonjour $nomComplet',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.blueGrey,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 9),

                const Text(
                  'Gestion générale de l’application et continuité de service.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 25),

                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    informationBox(
                      title: 'Identifiant',
                      value: identifiant,
                      icon: Icons.badge,
                      color: Colors.indigo,
                    ),
                    informationBox(
                      title: 'Profil',
                      value: 'Administrateur',
                      icon: Icons.verified_user,
                      color: Colors.blueGrey,
                    ),
                    informationBox(
                      title: 'Statut',
                      value:
                          (administrateur['statut'] ?? 'Actif')
                              .toString(),
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                  ],
                ),

                const SizedBox(height: 38),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fonctionnalités administratives',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Gérer les utilisateurs, les droits et les données générales de l’application.',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 24,
                  runSpacing: 24,
                  children: [
                    adminBox(
                      title: 'Gestion complète',
                      subtitle:
                          'Comptes, profils, ateliers, lignes, postes et checklists.',
                      icon: Icons.manage_accounts,
                      color: Colors.indigo,
                      onTap: () => ouvrirPage(
                        context,
                        const AgentMaitriseHomePage(),
                      ),
                    ),

                    adminBox(
                      title: 'Suivi des checklists',
                      subtitle:
                          'Consulter l’historique, les résultats et les anomalies.',
                      icon: Icons.history,
                      color: Colors.green,
                      onTap: () => ouvrirPage(
                        context,
                        const AgentMaitriseHistoriqueChecklistsPage(),
                      ),
                    ),

                    adminBox(
                      title: 'Gestion des droits',
                      subtitle:
                          'Attribuer et modifier les permissions de chaque profil.',
                      icon: Icons.security,
                      color: Colors.orange,
                      onTap: () => afficherFonctionProchaine(
                        context,
                        'La gestion des droits',
                      ),
                    ),

                    adminBox(
                      title: 'Remplacement temporaire',
                      subtitle:
                          'Attribuer temporairement les droits Leader ou Agent de maîtrise.',
                      icon: Icons.change_circle,
                      color: Colors.purple,
                      onTap: () => afficherFonctionProchaine(
                        context,
                        'Le remplacement temporaire',
                      ),
                    ),

                    adminBox(
                      title: 'Gestion des anomalies',
                      subtitle:
                          'Consulter les anomalies déclarées par les opérateurs.',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.red,
                      onTap: () => afficherFonctionProchaine(
                        context,
                        'La gestion des anomalies',
                      ),
                    ),

                    adminBox(
                      title: 'Paramètres',
                      subtitle:
                          'Configurer les paramètres généraux de l’application.',
                      icon: Icons.settings,
                      color: Colors.blueGrey,
                      onTap: () => afficherFonctionProchaine(
                        context,
                        'Les paramètres',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
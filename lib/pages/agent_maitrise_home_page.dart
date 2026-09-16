
import 'package:flutter/material.dart';

import '../app_data.dart';
import 'agent_maitrise_ateliers_page.dart';
import 'agent_maitrise_crud_page.dart';
import 'agent_maitrise_defauts_page.dart';
import 'agent_maitrise_employes_page.dart';
import 'agent_maitrise_historique_checklists_page.dart';
import 'checklist_builder_v2_page.dart';
import 'profil_dynamique_page.dart';
import 'agent_maitrise_resultats_veille_page.dart';

class AgentMaitriseHomePage extends StatefulWidget {
  const AgentMaitriseHomePage({super.key});

  @override
  State<AgentMaitriseHomePage> createState() =>
      _AgentMaitriseHomePageState();
}

class _AgentMaitriseHomePageState
    extends State<AgentMaitriseHomePage> {
  // ============================================================
  // NAVIGATION
  // ============================================================

  void ouvrirPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  // ============================================================
  // AJOUT PROFIL
  // ============================================================

  void ajouterProfilDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'Ajouter un profil',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nom du profil',
            hintText: 'Ex : Formateur, Maintenance...',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => _creerProfil(
            dialogContext,
            controller.text,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          ElevatedButton.icon(
            onPressed: () => _creerProfil(
              dialogContext,
              controller.text,
            ),
            icon: const Icon(Icons.add),
            label: const Text('Créer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  void _creerProfil(
    BuildContext dialogContext,
    String valeur,
  ) {
    final nom = valeur.trim();

    if (nom.isNotEmpty &&
        !AppData.profilsDynamiques.contains(nom)) {
      setState(() {
        AppData.profilsDynamiques.add(nom);
      });
    }

    Navigator.pop(dialogContext);
  }

  // ============================================================
  // HOME BOX
  // ============================================================

  Widget homeBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 260,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 195,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.black12,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: color,
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION
  // ============================================================

  Widget section(
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 34,
        bottom: 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BOUTON AJOUT PROFIL
  // ============================================================

  Widget ajouterProfilButton(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton.icon(
        onPressed: () => ajouterProfilDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un profil'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),

      appBar: AppBar(
        title: const Text('Agent de Maîtrise'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // ======================================================
            // GESTION DES COMPTES
            // ======================================================

            section(
              'Gestion des comptes',
              'Créer et gérer les profils essentiels : nom, prénom, secteur, atelier et statut.',
            ),

            ajouterProfilButton(context),

            const SizedBox(height: 16),

            Wrap(
              spacing: 20,
              runSpacing: 20,

              children: [
                // EMPLOYES
                homeBox(
                  title: 'Employés',
                  subtitle:
                      'Vue globale organisée par profil',
                  icon: Icons.badge,
                  color: Colors.indigo,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseEmployesPage(),
                  ),
                ),

                // LEADERS
                homeBox(
                  title: 'Leaders',
                  subtitle:
                      'Nom, prénom, secteur, atelier, statut',
                  icon: Icons.supervisor_account,
                  color: Colors.deepPurple,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseCrudPage(
                      title: 'Gestion des Leaders',
                      type: 'Leader',
                      icon: Icons.supervisor_account,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),

                // OPERATEURS
                homeBox(
                  title: 'Opérateurs',
                  subtitle:
                      'Nom, prénom, secteur, atelier, statut',
                  icon: Icons.person_add,
                  color: Colors.blue,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseCrudPage(
                      title: 'Gestion des Opérateurs',
                      type: 'Opérateur',
                      icon: Icons.person_add,
                      color: Colors.blue,
                    ),
                  ),
                ),

                // POLYVALENTS
                homeBox(
                  title: 'Polyvalents',
                  subtitle:
                      'Nom, prénom, secteur, atelier, statut',
                  icon: Icons.groups,
                  color: Colors.teal,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseCrudPage(
                      title: 'Gestion des Polyvalents',
                      type: 'Polyvalent',
                      icon: Icons.groups,
                      color: Colors.teal,
                    ),
                  ),
                ),

                // TECHNICIENS
                homeBox(
                  title: 'Techniciens',
                  subtitle:
                      'Nom, prénom, secteur, atelier, statut',
                  icon: Icons.engineering,
                  color: Colors.orange,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseCrudPage(
                      title: 'Gestion des Techniciens',
                      type: 'Technicien',
                      icon: Icons.engineering,
                      color: Colors.orange,
                    ),
                  ),
                ),

                // PROFILS DYNAMIQUES
                ...AppData.profilsDynamiques.map(
                  (profil) => homeBox(
                    title: profil,
                    subtitle: 'Profil personnalisé',
                    icon: Icons.person_pin,
                    color: Colors.brown,
                    onTap: () => ouvrirPage(
                      context,
                      ProfilDynamiquePage(
                        profil: profil,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ======================================================
            // CONFIGURATION
            // ======================================================

            section(
              'Configuration',
              'Préparer les données usine avant la création du plan de production.',
            ),

            Wrap(
              spacing: 20,
              runSpacing: 20,

              children: [
                // ZONES
                homeBox(
                  title: 'Zones',
                  subtitle:
                      'Code, nom, description, responsable',
                  icon: Icons.location_on,
                  color: Colors.red,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseCrudPage(
                      title: 'Gestion des Zones',
                      type: 'Zone',
                      icon: Icons.location_on,
                      color: Colors.red,
                    ),
                  ),
                ),

                // LIGNES
                homeBox(
                  title: 'Lignes',
                  subtitle:
                      'Code, zone, équipe par défaut',
                  icon: Icons.alt_route,
                  color: Colors.blue,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseCrudPage(
                      title: 'Gestion des Lignes',
                      type: 'Ligne',
                      icon: Icons.alt_route,
                      color: Colors.blue,
                    ),
                  ),
                ),

                // POSTES
                homeBox(
                  title: 'Postes',
                  subtitle:
                      'Ligne, zone, type et EPI obligatoire',
                  icon: Icons.precision_manufacturing,
                  color: Colors.orange,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseCrudPage(
                      title: 'Gestion des Postes',
                      type: 'Poste',
                      icon: Icons.precision_manufacturing,
                      color: Colors.orange,
                    ),
                  ),
                ),

                // EQUIPES
                homeBox(
                  title: 'Équipes',
                  subtitle:
                      'Nom, heure de début et heure de fin',
                  icon: Icons.schedule,
                  color: Colors.green,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseCrudPage(
                      title: 'Gestion des Équipes',
                      type: 'Équipe',
                      icon: Icons.schedule,
                      color: Colors.green,
                    ),
                  ),
                ),

                // ==================================================
                // CHECKLISTS
                // ==================================================

                homeBox(
                  title: 'Checklists',
                  subtitle:
                      'Créer, structurer et affecter les checklists',
                  icon: Icons.checklist,
                  color: Colors.purple,

                  onTap: () {
                    debugPrint(
                      '========================================',
                    );
                    debugPrint(
                      '=== CLIC SUR CHECKLIST ===',
                    );
                    debugPrint(
                      '=== Navigation vers ChecklistBuilderV2Page ===',
                    );
                    debugPrint(
                      '========================================',
                    );

                    try {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) {
                            debugPrint(
                              '=== ChecklistBuilderV2Page créée ===',
                            );

                            return const ChecklistBuilderV2Page();
                          },
                        ),
                      ).then((_) {
                        debugPrint(
                          '=== Retour depuis ChecklistBuilderV2Page ===',
                        );

                        if (mounted) {
                          setState(() {});
                        }
                      });
                    } catch (e, stackTrace) {
                      debugPrint(
                        '========================================',
                      );
                      debugPrint(
                        '=== ERREUR NAVIGATION CHECKLIST ===',
                      );
                      debugPrint(
                        'Erreur : $e',
                      );
                      debugPrint(
                        'StackTrace : $stackTrace',
                      );
                      debugPrint(
                        '========================================',
                      );
                    }
                  },
                ),
              ],
            ),

            // ======================================================
            // ORGANISATION PRODUCTION
            // ======================================================

            section(
              'Organisation production',
              'Accéder aux ateliers et préparer l’organisation terrain.',
            ),

            Wrap(
              spacing: 20,
              runSpacing: 20,

              children: [
                // ATELIERS
                homeBox(
                  title: 'Ateliers',
                  subtitle:
                      'Soudure, peinture, assemblage',
                  icon: Icons.factory,
                  color: Colors.red,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseAteliersPage(),
                  ),
                ),

                // RESULTATS DE LA VEILLE
                homeBox(
                  title: 'Résultats de la veille',
                  subtitle:
                      'Saisir l’objectif, la production, la quantité, la qualité et le commentaire',
                  icon: Icons.history_toggle_off,
                  color: Colors.brown,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseResultatsVeillePage(),
                  ),
                ),

                // SUIVI CHECKLISTS
                homeBox(
                  title: 'Suivi des checklists',
                  subtitle:
                      'Historique, opérateurs, dates, heures et anomalies',
                  icon: Icons.history,
                  color: Colors.indigo,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseHistoriqueChecklistsPage(),
                  ),
                ),

                // DEFAUTS
                homeBox(
                  title: 'Défauts',
                  subtitle:
                      'Consulter, affecter, corriger et clôturer les anomalies',
                  icon: Icons.report_problem,
                  color: Colors.red,
                  onTap: () => ouvrirPage(
                    context,
                    const AgentMaitriseDefautsPage(),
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


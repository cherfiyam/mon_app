import 'package:flutter/material.dart';

import '../app_data.dart';
import 'operateur_checklist_execution_page.dart';

class OperateurChecklistsPage extends StatelessWidget {
  const OperateurChecklistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> checklists =
        AppData.checklistsOperateurConnecte;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Mes checklists',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF202124),
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: checklists.isEmpty
                ? const _AucuneChecklist()
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _ResumeSession(
                        nombreChecklists: checklists.length,
                      ),
                      const SizedBox(height: 20),
                      ...checklists.map(
                        (checklist) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _ChecklistCard(
                            checklist: checklist,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _ResumeSession extends StatelessWidget {
  final int nombreChecklists;

  const _ResumeSession({
    required this.nombreChecklists,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD71920),
            Color(0xFF9B1117),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppData.posteOperateurConnecte,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${AppData.atelierOperateurConnecte} • '
            '${AppData.ligneOperateurConnecte}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.mood_rounded,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                'Humeur : ${AppData.humeurSelectionnee}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '$nombreChecklists checklist(s)',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  final Map<String, dynamic> checklist;

  const _ChecklistCard({
    required this.checklist,
  });

  @override
  Widget build(BuildContext context) {
    final String id = (checklist['id'] ?? '').toString();
    final String titre = (checklist['titre'] ?? 'Checklist').toString();
    final String description =
        (checklist['description'] ?? '').toString();
    final List<dynamic> points =
        (checklist['points'] as List<dynamic>?) ?? const [];
    final bool terminee = AppData.checklistDone[
          '${AppData.matriculeOperateurConnecte}|$id'
        ] ??
        false;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: terminee
              ? const Color(0xFF2E7D32).withOpacity(0.35)
              : const Color(0xFFE2E6EA),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  OperateurChecklistExecutionPage(
                checklist: checklist,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: terminee
                      ? const Color(0xFF2E7D32).withOpacity(0.10)
                      : const Color(0xFFD71920).withOpacity(0.09),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  terminee
                      ? Icons.check_circle_rounded
                      : Icons.fact_check_outlined,
                  color: terminee
                      ? const Color(0xFF2E7D32)
                      : const Color(0xFFD71920),
                  size: 31,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF202124),
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Color(0xFF636E72),
                        ),
                      ),
                    ],
                    const SizedBox(height: 9),
                    Text(
                      '${points.length} point(s) de contrôle',
                      style: const TextStyle(
                        color: Color(0xFF8B949E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                terminee
                    ? Icons.done_all_rounded
                    : Icons.arrow_forward_ios_rounded,
                color: terminee
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFF8B949E),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AucuneChecklist extends StatelessWidget {
  const _AucuneChecklist();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.playlist_remove_rounded,
            size: 90,
            color: Color(0xFF8B949E),
          ),
          const SizedBox(height: 20),
          const Text(
            'Aucune checklist disponible',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: Color(0xFF202124),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Aucune checklist n’est associée au poste '
            '${AppData.posteOperateurConnecte}.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF636E72),
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

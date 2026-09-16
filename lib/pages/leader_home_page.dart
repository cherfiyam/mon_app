import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

import '../app_data.dart';
import 'leader_anomalies_page.dart';
import 'leader_reunion_matinale_page.dart';

class LeaderHomePage extends StatefulWidget {
  const LeaderHomePage({super.key});

  @override
  State<LeaderHomePage> createState() => _LeaderHomePageState();
}

class _LeaderHomePageState extends State<LeaderHomePage> {
  Future<void> ouvrirPage(BuildContext context, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );

    if (mounted) setState(() {});
  }

  Widget sectionTitle(String title, String subtitle, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 34, bottom: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.red,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget homeBox({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    int badge = 0,
  }) {
    return SizedBox(
      width: 260,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 190,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: color,
                    child: Icon(icon, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (badge > 0)
              Positioned(
                right: -7,
                top: -7,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(
                    badge.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget notificationReunions() {
    final nombre = AppData.nombreFeuillesEnAttenteLeader;
    final feuilles = AppData.feuillesEnAttenteLeader;
    final derniere = feuilles.isEmpty ? null : feuilles.last;

    return InkWell(
      onTap: nombre == 0
          ? null
          : () => ouvrirPage(context, const LeaderReunionMatinalePage()),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: (nombre == 0 ? Colors.green : Colors.orange).withOpacity(0.10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: nombre == 0 ? Colors.green : Colors.orange,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: nombre == 0 ? Colors.green : Colors.orange,
              child: Icon(
                nombre == 0 ? Icons.check : Icons.notifications_active,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre == 0
                        ? 'Aucune nouvelle feuille en attente'
                        : '$nombre nouvelle(s) feuille(s) de réunion',
                    style: TextStyle(
                      color: nombre == 0 ? Colors.green : Colors.deepOrange,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (derniere != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${derniere['numero']} • ${derniere['atelier']} • ${derniere['ligne']} • ${derniere['equipe']}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ],
              ),
            ),
            if (nombre > 0)
              const Icon(Icons.chevron_right, color: Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget boxRow(List<Widget> boxes) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 20,
        runSpacing: 20,
        children: boxes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nouvelles = AppData.nombreFeuillesEnAttenteLeader;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Espace Leader'),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1250),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Espace Leader',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pilotage quotidien : réunion matinale et suivi des anomalies terrain.',
                  style: TextStyle(color: Colors.black54, fontSize: 15),
                ),
                const SizedBox(height: 22),
                notificationReunions(),
                sectionTitle(
                  'Pilotage production',
                  'Réunion matinale et anomalies.',
                  Icons.groups,
                ),
                boxRow([
                  homeBox(
                    title: 'Réunion Matinale',
                    subtitle: nouvelles > 0
                        ? '$nouvelles feuille(s) en attente.'
                        : 'Préparer la réunion du jour.',
                    icon: Icons.groups,
                    color: Colors.green,
                    badge: nouvelles,
                    onTap: () => ouvrirPage(
                      context,
                      const LeaderReunionMatinalePage(),
                    ),
                  ),
                  homeBox(
                    title: 'Anomalies',
                    subtitle: 'Déclarer et suivre les anomalies.',
                    icon: Icons.warning_amber_rounded,
                    color: Colors.orange,
                    onTap: () => ouvrirPage(
                      context,
                      const LeaderAnomaliesPage(),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

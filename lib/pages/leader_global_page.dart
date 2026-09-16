import 'package:flutter/material.dart';

import 'leader_presence_page.dart';
import 'leader_team_meeting_page.dart';
import 'leader_audit_page.dart';
import 'leader_back_office_page.dart';
import 'leader_checklist_page.dart';

class LeaderGlobalPage extends StatefulWidget {
  const LeaderGlobalPage({super.key});

  @override
  State<LeaderGlobalPage> createState() => _LeaderGlobalPageState();
}

class _LeaderGlobalPageState extends State<LeaderGlobalPage> {
  String poste = 'Tous les postes';
  String equipe = 'Équipe A — Matin';
  String periode = 'Aujourd’hui';

  final List<Map<String, dynamic>> widgetsActifs = [
    {
      'id': 'preparer',
      'titre': 'Préparer réunion',
      'subtitle': 'Préparer la réunion matinale HS.',
      'icon': Icons.edit_calendar,
      'color': Colors.orange,
      'taille': 'M',
    },
    {
      'id': 'lancer',
      'titre': 'Lancer réunion',
      'subtitle': 'Accéder à la réunion matinale HS.',
      'icon': Icons.play_circle_fill,
      'color': Colors.green,
      'taille': 'M',
    },
    {
      'id': 'audit',
      'titre': 'Audit',
      'subtitle': 'Lancer un audit terrain.',
      'icon': Icons.fact_check,
      'color': Colors.red,
      'taille': 'M',
    },
    {
      'id': 'backoffice',
      'titre': 'Back Office',
      'subtitle': 'Pilotage des effectifs et indicateurs.',
      'icon': Icons.dashboard_customize,
      'color': Colors.teal,
      'taille': 'M',
    },
    {
      'id': 'checklist',
      'titre': 'Checklist',
      'subtitle': 'Créer les postes et les checklists.',
      'icon': Icons.checklist,
      'color': Colors.purple,
      'taille': 'M',
    },
  ];

  final List<Map<String, dynamic>> bibliotheque = [
    {
      'id': 'preparer',
      'titre': 'Préparer réunion',
      'subtitle': 'Préparer la réunion matinale HS.',
      'icon': Icons.edit_calendar,
      'color': Colors.orange,
    },
    {
      'id': 'lancer',
      'titre': 'Lancer réunion',
      'subtitle': 'Accéder à la réunion matinale HS.',
      'icon': Icons.play_circle_fill,
      'color': Colors.green,
    },
    {
      'id': 'audit',
      'titre': 'Audit',
      'subtitle': 'Lancer un audit terrain.',
      'icon': Icons.fact_check,
      'color': Colors.red,
    },
    {
      'id': 'backoffice',
      'titre': 'Back Office',
      'subtitle': 'Pilotage des effectifs et indicateurs.',
      'icon': Icons.dashboard_customize,
      'color': Colors.teal,
    },
    {
      'id': 'checklist',
      'titre': 'Checklist',
      'subtitle': 'Créer les postes et les checklists.',
      'icon': Icons.checklist,
      'color': Colors.purple,
    },
  ];

  double largeurWidget(String taille) {
    if (taille == 'S') return 280;
    if (taille == 'L') return 560;
    return 380;
  }

  double hauteurWidget(String taille) {
    if (taille == 'S') return 200;
    if (taille == 'L') return 320;
    return 250;
  }

  void ouvrirPage(String id) {
    Widget page;

    switch (id) {
      case 'preparer':
        page = const LeaderPresencePage();
        break;
      case 'lancer':
        page = const LeaderTeamMeetingPage();
        break;
      case 'audit':
        page = const LeaderAuditPage();
        break;
      case 'backoffice':
        page = const LeaderBackOfficePage();
        break;
      case 'checklist':
        page = const LeaderChecklistPage();
        break;
      default:
        page = const LeaderBackOfficePage();
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void ajouterWidget(Map<String, dynamic> widget) {
    setState(() {
      widgetsActifs.add({
        ...widget,
        'taille': 'M',
      });
    });

    Navigator.pop(context);
  }

  void supprimerWidget(int index) {
    setState(() {
      widgetsActifs.removeAt(index);
    });
  }

  void modifierWidget(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Modifier la taille du widget',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.crop_square),
              title: const Text('Petite taille'),
              onTap: () {
                setState(() {
                  widgetsActifs[index]['taille'] = 'S';
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Taille moyenne'),
              onTap: () {
                setState(() {
                  widgetsActifs[index]['taille'] = 'M';
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.open_in_full),
              title: const Text('Grande taille'),
              onTap: () {
                setState(() {
                  widgetsActifs[index]['taille'] = 'L';
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void ouvrirAjoutWidget() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ajouter un widget',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  children: bibliotheque.map((w) {
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: w['color'],
                          child: Icon(
                            w['icon'],
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          w['titre'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(w['subtitle']),
                        trailing: const Icon(
                          Icons.add_circle,
                          color: Colors.green,
                        ),
                        onTap: () => ajouterWidget(w),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void deplacerWidget(int oldIndex, int newIndex) {
    setState(() {
      final item = widgetsActifs.removeAt(oldIndex);
      widgetsActifs.insert(newIndex, item);
    });
  }

  Widget filtre({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return SizedBox(
      width: 190,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          isDense: true,
        ),
        items: items.map((e) {
          return DropdownMenuItem(
            value: e,
            child: Text(e),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget topBar() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.black12),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: Colors.blue,
              child: Icon(
                Icons.dashboard,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            const SizedBox(
              width: 260,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tableau de bord — Production',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Vue globale leader - pilotage terrain',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 24),
            filtre(
              label: 'Poste de travail',
              value: poste,
              items: const [
                'Tous les postes',
                'Assemblage',
                'Production',
                'Qualité',
                'Maintenance',
              ],
              onChanged: (v) {
                setState(() {
                  poste = v!;
                });
              },
            ),
            const SizedBox(width: 12),
            filtre(
              label: 'Équipe',
              value: equipe,
              items: const [
                'Équipe A — Matin',
                'Équipe B — Après-midi',
                'Équipe C — Nuit',
              ],
              onChanged: (v) {
                setState(() {
                  equipe = v!;
                });
              },
            ),
            const SizedBox(width: 12),
            filtre(
              label: 'Période',
              value: periode,
              items: const [
                'Aujourd’hui',
                'Cette semaine',
                'Ce mois',
              ],
              onChanged: (v) {
                setState(() {
                  periode = v!;
                });
              },
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: ouvrirAjoutWidget,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un widget'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Disposition sauvegardée'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              icon: const Icon(Icons.save),
              label: const Text('Sauvegarder'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget widgetCard(Map<String, dynamic> data, int index) {
    final width = largeurWidget(data['taille']);
    final height = hauteurWidget(data['taille']);

    return DragTarget<int>(
      onAcceptWithDetails: (details) {
        deplacerWidget(details.data, index);
      },
      builder: (context, candidateData, rejectedData) {
        return LongPressDraggable<int>(
          data: index,
          feedback: Material(
            color: Colors.transparent,
            child: Opacity(
              opacity: 0.85,
              child: SizedBox(
                width: width,
                height: height,
                child: cardContent(data, index),
              ),
            ),
          ),
          child: SizedBox(
            width: width,
            height: height,
            child: cardContent(data, index),
          ),
        );
      },
    );
  }

  Widget cardContent(Map<String, dynamic> data, int index) {
    return InkWell(
      onTap: () => ouvrirPage(data['id']),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(
                  Icons.drag_indicator,
                  color: Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    data['titre'],
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Modifier',
                  onPressed: () => modifierWidget(index),
                  icon: const Icon(
                    Icons.settings,
                    color: Colors.orange,
                  ),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  onPressed: () => supprimerWidget(index),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: data['taille'] == 'L' ? 48 : 38,
                      backgroundColor: data['color'],
                      child: Icon(
                        data['icon'],
                        color: Colors.white,
                        size: data['taille'] == 'L' ? 48 : 38,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      data['titre'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      data['subtitle'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Cliquez pour ouvrir',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.widgets_outlined,
              size: 70,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucun widget affiché',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cliquez sur "+ Ajouter un widget" pour construire votre vue globale.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: ouvrirAjoutWidget,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un widget'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Column(
        children: [
          topBar(),
          Expanded(
            child: widgetsActifs.isEmpty
                ? emptyState()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Wrap(
                      spacing: 26,
                      runSpacing: 26,
                      children: List.generate(
                        widgetsActifs.length,
                        (index) => widgetCard(
                          widgetsActifs[index],
                          index,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
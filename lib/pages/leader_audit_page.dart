import 'package:flutter/material.dart';
import '../app_data.dart';

class LeaderAuditPage extends StatefulWidget {
  const LeaderAuditPage({super.key});

  @override
  State<LeaderAuditPage> createState() => _LeaderAuditPageState();
}

class _LeaderAuditPageState extends State<LeaderAuditPage> {
  final List<Map<String, dynamic>> widgetsActifs = [
    {'id': 'audit_en_cours', 'titre': 'Audit en cours', 'taille': 'M'},
    {'id': 'audits_realises', 'titre': 'Audits réalisés', 'taille': 'M'},
    {'id': 'non_conformites', 'titre': 'Non-conformités', 'taille': 'M'},
    {'id': 'historique', 'titre': 'Historique audits', 'taille': 'L'},
  ];

  final List<Map<String, dynamic>> bibliotheque = [
    {'id': 'audit_en_cours', 'titre': 'Audit en cours'},
    {'id': 'audits_realises', 'titre': 'Audits réalisés'},
    {'id': 'non_conformites', 'titre': 'Non-conformités'},
    {'id': 'historique', 'titre': 'Historique audits'},
  ];

  double largeur(String taille) {
    if (taille == 'S') return 330;
    if (taille == 'L') return 760;
    return 500;
  }

  double hauteur(String taille) {
    if (taille == 'S') return 240;
    if (taille == 'L') return 420;
    return 320;
  }

  IconData iconWidget(String id) {
    switch (id) {
      case 'audit_en_cours':
        return Icons.search;
      case 'audits_realises':
        return Icons.fact_check;
      case 'non_conformites':
        return Icons.warning_amber_rounded;
      case 'historique':
        return Icons.history;
      default:
        return Icons.widgets;
    }
  }

  Color colorWidget(String id) {
    switch (id) {
      case 'audit_en_cours':
        return Colors.orange;
      case 'audits_realises':
        return Colors.green;
      case 'non_conformites':
        return Colors.red;
      case 'historique':
        return Colors.blueGrey;
      default:
        return Colors.red;
    }
  }

  void ajouterWidget(Map<String, dynamic> widget) {
    setState(() {
      widgetsActifs.add({
        'id': widget['id'],
        'titre': widget['titre'],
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

  void dupliquerWidget(int index) {
    setState(() {
      final copie = Map<String, dynamic>.from(widgetsActifs[index]);
      widgetsActifs.insert(index + 1, copie);
    });
  }

  void modifierTaille(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Modifier la taille',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Petite'),
              onTap: () {
                setState(() => widgetsActifs[index]['taille'] = 'S');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Moyenne'),
              onTap: () {
                setState(() => widgetsActifs[index]['taille'] = 'M');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Grande'),
              onTap: () {
                setState(() => widgetsActifs[index]['taille'] = 'L');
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              const Text(
                'Ajouter un widget audit',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ...bibliotheque.map((w) {
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorWidget(w['id']),
                      child: Icon(iconWidget(w['id']), color: Colors.white),
                    ),
                    title: Text(
                      w['titre'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: ElevatedButton.icon(
                      onPressed: () => ajouterWidget(w),
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter'),
                    ),
                  ),
                );
              }),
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

  Widget contenuWidget(String id) {
    switch (id) {
      case 'audit_en_cours':
        return const Center(
          child: Text(
            'Audit poste Assemblage\nStatut : En cours',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        );

      case 'audits_realises':
        return const Center(
          child: Text(
            '12\nAudits réalisés aujourd’hui',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 'non_conformites':
        return const Center(
          child: Text(
            '3\nNon-conformités détectées',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        );

      case 'historique':
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              Colors.red.withOpacity(0.10),
            ),
            columns: const [
              DataColumn(label: Text('Poste')),
              DataColumn(label: Text('Statut')),
              DataColumn(label: Text('Date')),
              DataColumn(label: Text('Responsable')),
            ],
            rows: const [
              DataRow(cells: [
                DataCell(Text('Assemblage')),
                DataCell(Text('Conforme')),
                DataCell(Text('Aujourd’hui')),
                DataCell(Text('Leader')),
              ]),
              DataRow(cells: [
                DataCell(Text('Qualité')),
                DataCell(Text('Non conforme')),
                DataCell(Text('Aujourd’hui')),
                DataCell(Text('Qualité')),
              ]),
              DataRow(cells: [
                DataCell(Text('Maintenance')),
                DataCell(Text('À suivre')),
                DataCell(Text('Hier')),
                DataCell(Text('Maintenance')),
              ]),
            ],
          ),
        );

      default:
        return const Text('Widget inconnu');
    }
  }

  Widget widgetCard(Map<String, dynamic> data, int index, double maxWidth) {
    final bool isSmall = maxWidth < 800;
    final double width = isSmall ? maxWidth : largeur(data['taille']);
    final double height = hauteur(data['taille']);

    return DragTarget<int>(
      onAcceptWithDetails: (details) {
        deplacerWidget(details.data, index);
      },
      builder: (_, _, _) {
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
    final id = data['id'];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.drag_indicator, color: Colors.grey),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: colorWidget(id),
                child: Icon(iconWidget(id), color: Colors.white),
              ),
              const SizedBox(width: 10),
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
                onPressed: () => modifierTaille(index),
                icon: const Icon(Icons.settings, color: Colors.orange),
              ),
              IconButton(
                onPressed: () => dupliquerWidget(index),
                icon: const Icon(Icons.copy, color: Colors.blue),
              ),
              IconButton(
                onPressed: () => supprimerWidget(index),
                icon: const Icon(Icons.close, color: Colors.red),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: contenuWidget(id),
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: ElevatedButton.icon(
        onPressed: ouvrirAjoutWidget,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un widget audit'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Audit'),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: ouvrirAjoutWidget,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: widgetsActifs.isEmpty
          ? emptyState()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Wrap(
                    spacing: 26,
                    runSpacing: 26,
                    children: List.generate(
                      widgetsActifs.length,
                      (index) => widgetCard(
                        widgetsActifs[index],
                        index,
                        constraints.maxWidth,
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
    );
} 

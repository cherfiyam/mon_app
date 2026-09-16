import 'package:flutter/material.dart';
import '../app_data.dart';

class LeaderChecklistPage extends StatefulWidget {
  const LeaderChecklistPage({super.key});

  @override
  State<LeaderChecklistPage> createState() => _LeaderChecklistPageState();
}

class _LeaderChecklistPageState extends State<LeaderChecklistPage> {
  final List<Map<String, dynamic>> widgetsActifs = [
    {'id': 'resume', 'titre': 'Résumé checklists', 'taille': 'M'},
    {'id': 'validees', 'titre': 'Checklists validées', 'taille': 'M'},
    {'id': 'attente', 'titre': 'Checklists en attente', 'taille': 'M'},
    {'id': 'liste', 'titre': 'Liste des checklists', 'taille': 'L'},
  ];

  final List<Map<String, dynamic>> bibliotheque = [
    {'id': 'resume', 'titre': 'Résumé checklists'},
    {'id': 'validees', 'titre': 'Checklists validées'},
    {'id': 'attente', 'titre': 'Checklists en attente'},
    {'id': 'liste', 'titre': 'Liste des checklists'},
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
      case 'resume':
        return Icons.dashboard;
      case 'validees':
        return Icons.check_circle;
      case 'attente':
        return Icons.pending;
      case 'liste':
        return Icons.checklist;
      default:
        return Icons.widgets;
    }
  }

  Color colorWidget(String id) {
    switch (id) {
      case 'resume':
        return Colors.indigo;
      case 'validees':
        return Colors.green;
      case 'attente':
        return Colors.orange;
      case 'liste':
        return Colors.purple;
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
    setState(() => widgetsActifs.removeAt(index));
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
        title: const Text('Modifier la taille'),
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
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            children: [
              const Text(
                'Ajouter un widget checklist',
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
                    title: Text(w['titre']),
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
    final total = AppData.operateurs.length;
    final validees = AppData.checklistDone.values.where((v) => v).length;
    final attente = total - validees;

    switch (id) {
      case 'resume':
        return Center(
          child: Text(
            '$validees / $total\nchecklists validées',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),
        );

      case 'validees':
        return Column(
          children: AppData.checklistDone.entries
              .where((e) => e.value == true)
              .map(
                (e) => ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(e.key),
                  subtitle: const Text('Checklist validée'),
                ),
              )
              .toList(),
        );

      case 'attente':
        return Column(
          children: AppData.operateurs.where((op) {
            return AppData.checklistDone[op['nom']] != true;
          }).map((op) {
            return ListTile(
              leading: const Icon(Icons.pending, color: Colors.orange),
              title: Text(op['nom'].toString()),
              subtitle: Text(op['poste'].toString()),
            );
          }).toList(),
        );

      case 'liste':
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              Colors.red.withOpacity(0.10),
            ),
            columns: const [
              DataColumn(label: Text('Opérateur')),
              DataColumn(label: Text('Poste')),
              DataColumn(label: Text('Zone')),
              DataColumn(label: Text('Statut checklist')),
            ],
            rows: AppData.operateurs.map((op) {
              final done = AppData.checklistDone[op['nom']] == true;
              return DataRow(
                cells: [
                  DataCell(Text(op['nom'].toString())),
                  DataCell(Text(op['poste'].toString())),
                  DataCell(Text(op['zone'].toString())),
                  DataCell(
                    Text(
                      done ? 'Validée' : 'En attente',
                      style: TextStyle(
                        color: done ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Checklist'),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: ouvrirAjoutWidget,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SingleChildScrollView(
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
}
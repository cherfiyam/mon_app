import 'package:flutter/material.dart';
import '../app_data.dart';

class ChecklistBuilderPage extends StatefulWidget {
  const ChecklistBuilderPage({super.key});

  @override
  State<ChecklistBuilderPage> createState() => _ChecklistBuilderPageState();
}

class _ChecklistBuilderPageState extends State<ChecklistBuilderPage> {
  final TextEditingController nomChecklistController = TextEditingController();
  final TextEditingController ligneController = TextEditingController();
  final TextEditingController elementController = TextEditingController();

  String atelier = 'Soudure';
  String typeChecklist = 'Démarrage';

  List<Map<String, dynamic>> get checklists => AppData.checklistsDynamiques;

  void ajouterChecklist() {
    if (nomChecklistController.text.trim().isEmpty ||
        ligneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Remplir le nom et la ligne/poste'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      checklists.add({
        'atelier': atelier,
        'ligne': ligneController.text.trim(),
        'nom': nomChecklistController.text.trim(),
        'type': typeChecklist,
        'elements': <String>[],
      });

      nomChecklistController.clear();
      ligneController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Checklist créée. Clique sur Voir pour ajouter les éléments.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void supprimerChecklist(int index) {
    setState(() {
      checklists.removeAt(index);
    });
  }

  void gererElements(int index) {
    final checklist = checklists[index];
    final List<String> elements = List<String>.from(checklist['elements']);

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text('Éléments - ${checklist['nom']}'),
            content: SizedBox(
              width: 600,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: elementController,
                          decoration: const InputDecoration(
                            labelText: 'Ajouter un élément',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (elementController.text.trim().isEmpty) return;

                          setDialogState(() {
                            elements.add(elementController.text.trim());
                            elementController.clear();
                          });
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 300,
                    child: ListView.builder(
                      itemCount: elements.length,
                      itemBuilder: (context, i) {
                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.check_circle_outline,
                              color: Colors.green,
                            ),
                            title: Text(elements[i]),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setDialogState(() {
                                  elements.removeAt(i);
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    checklists[index]['elements'] = List<String>.from(elements);
                  });

                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Éléments enregistrés. Disponible côté opérateur.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                icon: const Icon(Icons.save),
                label: const Text('Enregistrer'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget checklistTable() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            Colors.red.withOpacity(0.10),
          ),
          columns: const [
            DataColumn(label: Text('Atelier')),
            DataColumn(label: Text('Ligne / Poste')),
            DataColumn(label: Text('Nom checklist')),
            DataColumn(label: Text('Type')),
            DataColumn(label: Text('Nb éléments')),
            DataColumn(label: Text('Éléments')),
            DataColumn(label: Text('Supprimer')),
          ],
          rows: List.generate(checklists.length, (index) {
            final checklist = checklists[index];
            final elements = List<String>.from(checklist['elements'] ?? []);

            return DataRow(
              cells: [
                DataCell(Text(checklist['atelier'].toString())),
                DataCell(Text(checklist['ligne'].toString())),
                DataCell(
                  Text(
                    checklist['nom'].toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(Text(checklist['type'].toString())),
                DataCell(Text(elements.length.toString())),
                DataCell(
                  ElevatedButton.icon(
                    onPressed: () => gererElements(index),
                    icon: const Icon(Icons.list),
                    label: const Text('Voir'),
                  ),
                ),
                DataCell(
                  IconButton(
                    onPressed: () => supprimerChecklist(index),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nomChecklistController.dispose();
    ligneController.dispose();
    elementController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final soudure =
        checklists.where((e) => e['atelier'] == 'Soudure').length.toString();
    final peinture =
        checklists.where((e) => e['atelier'] == 'Peinture').length.toString();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Gestion des Checklists'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Table des Checklists',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Créer une checklist puis ajouter ses éléments. Elle sera visible directement côté opérateur.',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 28),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                Chip(label: Text('Checklists Soudure : $soudure')),
                Chip(label: Text('Checklists Peinture : $peinture')),
                Chip(label: Text('Total : ${checklists.length}')),
              ],
            ),
            const SizedBox(height: 28),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Créer une checklist',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: 240,
                        child: DropdownButtonFormField<String>(
                          value: atelier,
                          decoration: const InputDecoration(
                            labelText: 'Atelier',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Soudure', child: Text('Soudure')),
                            DropdownMenuItem(value: 'Peinture', child: Text('Peinture')),
                            DropdownMenuItem(value: 'Assemblage', child: Text('Assemblage')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              atelier = value!;
                            });
                          },
                        ),
                      ),
                      SizedBox(
                        width: 260,
                        child: TextField(
                          controller: ligneController,
                          decoration: const InputDecoration(
                            labelText: 'Ligne / Poste',
                            hintText: 'Ex : Presse 1000T',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 260,
                        child: TextField(
                          controller: nomChecklistController,
                          decoration: const InputDecoration(
                            labelText: 'Nom checklist',
                            hintText: 'Ex : Sécurité Machine',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 220,
                        child: DropdownButtonFormField<String>(
                          value: typeChecklist,
                          decoration: const InputDecoration(
                            labelText: 'Type',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Démarrage', child: Text('Démarrage')),
                            DropdownMenuItem(value: 'Sécurité', child: Text('Sécurité')),
                            DropdownMenuItem(value: 'Machine', child: Text('Machine')),
                            DropdownMenuItem(value: 'Matière', child: Text('Matière')),
                            DropdownMenuItem(value: 'EPI', child: Text('EPI')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              typeChecklist = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: ajouterChecklist,
                      icon: const Icon(Icons.add),
                      label: const Text('AJOUTER CHECKLIST'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            checklistTable(),
          ],
        ),
      ),
    );
  }
  }
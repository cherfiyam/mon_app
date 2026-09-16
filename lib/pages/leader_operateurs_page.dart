import 'package:flutter/material.dart';
import 'package:mon_app/app_data.dart';

class LeaderOperateursPage extends StatefulWidget {
  const LeaderOperateursPage({super.key});

  @override
  State<LeaderOperateursPage> createState() => _LeaderOperateursPageState();
}

class _LeaderOperateursPageState extends State<LeaderOperateursPage> {
  final TextEditingController nomController = TextEditingController();
  final TextEditingController matriculeController = TextEditingController();
  final TextEditingController zoneController = TextEditingController();
  final TextEditingController posteController = TextEditingController();

  void clearFields() {
    nomController.clear();
    matriculeController.clear();
    zoneController.clear();
    posteController.clear();
  }

  Widget badge(String statut) {
    final bool actif = statut == 'Actif';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: actif ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        statut,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void dupliquerOperateur(int index) {
    final original = AppData.operateurs[index];

    final copie = Map<String, dynamic>.from(original);
    copie['nom'] = '${original['nom']} copie';
    copie['matricule'] = '${original['matricule']}_COPY';

    setState(() {
      AppData.operateurs.insert(index + 1, copie);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opérateur dupliqué'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void openForm({Map<String, dynamic>? operateur, int? index}) {
    String statut = operateur?['statut'] ?? 'Actif';

    if (operateur != null) {
      nomController.text = operateur['nom'].toString();
      matriculeController.text = operateur['matricule'].toString();
      zoneController.text = operateur['zone'].toString();
      posteController.text = operateur['poste'].toString();
    } else {
      clearFields();
    }

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(
            operateur == null ? 'Ajouter un opérateur' : 'Modifier opérateur',
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: const InputDecoration(
                    labelText: 'Nom opérateur',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: matriculeController,
                  decoration: const InputDecoration(
                    labelText: 'Matricule',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: zoneController,
                  decoration: const InputDecoration(
                    labelText: 'Zone',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: posteController,
                  decoration: const InputDecoration(
                    labelText: 'Poste',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: statut,
                  decoration: const InputDecoration(
                    labelText: 'Statut',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Actif', child: Text('Actif')),
                    DropdownMenuItem(value: 'Inactif', child: Text('Inactif')),
                  ],
                  onChanged: (value) {
                    statut = value!;
                  },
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
                if (nomController.text.trim().isEmpty ||
                    matriculeController.text.trim().isEmpty ||
                    zoneController.text.trim().isEmpty ||
                    posteController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Veuillez remplir tous les champs'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final newOperateur = {
                  'nom': nomController.text.trim(),
                  'matricule': matriculeController.text.trim(),
                  'zone': zoneController.text.trim(),
                  'poste': posteController.text.trim(),
                  'statut': statut,
                };

                setState(() {
                  if (operateur == null) {
                    AppData.operateurs.add(newOperateur);
                  } else {
                    AppData.operateurs[index!] = newOperateur;
                  }
                });

                Navigator.pop(context);
              },
              icon: const Icon(Icons.save),
              label: const Text('Enregistrer'),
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

  void deleteOperateur(int index) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            'Supprimer opérateur',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text('Voulez-vous vraiment supprimer cet opérateur ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  AppData.operateurs.removeAt(index);
                });
                Navigator.pop(context);
              },
              icon: const Icon(Icons.delete),
              label: const Text('Supprimer'),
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

  Widget operateursTable() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
              ),
              child: DataTable(
                headingRowHeight: 60,
                dataRowMinHeight: 70,
                dataRowMaxHeight: 90,
                columnSpacing: 35,
                headingRowColor: WidgetStateProperty.all(
                  Colors.red.withOpacity(0.10),
                ),
                columns: const [
                  DataColumn(label: Text('Nom')),
                  DataColumn(label: Text('Matricule')),
                  DataColumn(label: Text('Zone')),
                  DataColumn(label: Text('Poste')),
                  DataColumn(label: Text('Statut')),
                  DataColumn(label: Text('Activer / Désactiver')),
                  DataColumn(label: Text('Dupliquer')),
                  DataColumn(label: Text('Modifier')),
                  DataColumn(label: Text('Supprimer')),
                ],
                rows: List.generate(AppData.operateurs.length, (index) {
                  final operateur = AppData.operateurs[index];

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          operateur['nom'].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(Text(operateur['matricule'].toString())),
                      DataCell(Text(operateur['zone'].toString())),
                      DataCell(Text(operateur['poste'].toString())),
                      DataCell(badge(operateur['statut'].toString())),
                      DataCell(
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              operateur['statut'] =
                                  operateur['statut'] == 'Actif'
                                      ? 'Inactif'
                                      : 'Actif';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: operateur['statut'] == 'Actif'
                                ? Colors.red
                                : Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            operateur['statut'] == 'Actif'
                                ? 'Désactiver'
                                : 'Activer',
                          ),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: 'Dupliquer',
                          icon: const Icon(Icons.copy, color: Colors.blue),
                          onPressed: () => dupliquerOperateur(index),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: 'Modifier',
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () {
                            openForm(
                              operateur: operateur,
                              index: index,
                            );
                          },
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: 'Supprimer',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteOperateur(index),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    nomController.dispose();
    matriculeController.dispose();
    zoneController.dispose();
    posteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Espace opérateurs'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmallScreen ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gestion des opérateurs',
              style: TextStyle(
                color: Colors.red,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tableau responsive avec ajout, modification, suppression et duplication des opérateurs.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),
            isSmallScreen
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.groups, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            'Opérateurs existants',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => openForm(),
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter opérateur'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 18,
                          ),
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.groups, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            'Opérateurs existants',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () => openForm(),
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Ajouter opérateur',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
            const SizedBox(height: 18),
            operateursTable(),
          ],
        ),
      ),
    );
  }
}
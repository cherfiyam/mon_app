import 'package:flutter/material.dart';

class ManagerLeadersPage extends StatefulWidget {
  const ManagerLeadersPage({super.key});

  @override
  State<ManagerLeadersPage> createState() => _ManagerLeadersPageState();
}

class _ManagerLeadersPageState extends State<ManagerLeadersPage> {
  final List<Map<String, dynamic>> leaders = [
    {
      'nom': 'Yamina C.',
      'identifiant': 'yamina.leader',
      'zone': 'Logistique',
      'responsabilite': 'Responsable équipe',
      'actif': true,
    },
    {
      'nom': 'Ahmed B.',
      'identifiant': 'ahmed.leader',
      'zone': 'Maintenance',
      'responsabilite': 'Responsable maintenance',
      'actif': true,
    },
    {
      'nom': 'Sarah M.',
      'identifiant': 'sarah.leader',
      'zone': 'Qualité',
      'responsabilite': 'Responsable qualité',
      'actif': false,
    },
    {
      'nom': 'Karim L.',
      'identifiant': 'karim.leader',
      'zone': 'Production',
      'responsabilite': 'Responsable ligne',
      'actif': true,
    },
  ];

  final TextEditingController nomController = TextEditingController();
  final TextEditingController identifiantController = TextEditingController();
  final TextEditingController zoneController = TextEditingController();
  final TextEditingController responsabiliteController =
      TextEditingController();

  void clearControllers() {
    nomController.clear();
    identifiantController.clear();
    zoneController.clear();
    responsabiliteController.clear();
  }

  Widget textField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget badge(bool actif) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: actif ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        actif ? 'Actif' : 'Inactif',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  void dupliquerLeader(int index) {
    final original = leaders[index];
    final copie = Map<String, dynamic>.from(original);

    copie['nom'] = '${original['nom']} copie';
    copie['identifiant'] = '${original['identifiant']}.copy';

    setState(() {
      leaders.insert(index + 1, copie);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Leader dupliqué'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void openLeaderDialog({Map<String, dynamic>? leader, int? index}) {
    if (leader != null) {
      nomController.text = leader['nom'];
      identifiantController.text = leader['identifiant'];
      zoneController.text = leader['zone'];
      responsabiliteController.text = leader['responsabilite'];
    } else {
      clearControllers();
    }

    bool actif = leader?['actif'] ?? true;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(
            leader == null ? 'Ajouter un leader' : 'Modifier leader',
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
                textField(nomController, 'Nom'),
                textField(identifiantController, 'Identifiant'),
                textField(zoneController, 'Zone'),
                textField(responsabiliteController, 'Responsabilité'),
                DropdownButtonFormField<bool>(
                  initialValue: actif,
                  decoration: const InputDecoration(
                    labelText: 'Statut',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: true, child: Text('Actif')),
                    DropdownMenuItem(value: false, child: Text('Inactif')),
                  ],
                  onChanged: (value) {
                    actif = value ?? true;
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
                    identifiantController.text.trim().isEmpty ||
                    zoneController.text.trim().isEmpty ||
                    responsabiliteController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Veuillez remplir tous les champs'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                final newLeader = {
                  'nom': nomController.text.trim(),
                  'identifiant': identifiantController.text.trim(),
                  'zone': zoneController.text.trim(),
                  'responsabilite': responsabiliteController.text.trim(),
                  'actif': actif,
                };

                setState(() {
                  if (leader == null) {
                    leaders.add(newLeader);
                  } else {
                    leaders[index!] = newLeader;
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

  void deleteLeader(int index) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            'Supprimer leader',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text('Voulez-vous vraiment supprimer ce leader ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  leaders.removeAt(index);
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

  Widget leadersTable() {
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
                  DataColumn(label: Text('Identifiant')),
                  DataColumn(label: Text('Zone')),
                  DataColumn(label: Text('Responsabilité')),
                  DataColumn(label: Text('Statut')),
                  DataColumn(label: Text('Activer / Désactiver')),
                  DataColumn(label: Text('Dupliquer')),
                  DataColumn(label: Text('Modifier')),
                  DataColumn(label: Text('Supprimer')),
                ],
                rows: List.generate(leaders.length, (index) {
                  final leader = leaders[index];

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          leader['nom'].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataCell(Text(leader['identifiant'].toString())),
                      DataCell(Text(leader['zone'].toString())),
                      DataCell(Text(leader['responsabilite'].toString())),
                      DataCell(badge(leader['actif'] == true)),
                      DataCell(
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              leader['actif'] = !(leader['actif'] == true);
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: leader['actif'] == true
                                ? Colors.red
                                : Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            leader['actif'] == true
                                ? 'Désactiver'
                                : 'Activer',
                          ),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: 'Dupliquer',
                          icon: const Icon(Icons.copy, color: Colors.blue),
                          onPressed: () => dupliquerLeader(index),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: 'Modifier',
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () {
                            openLeaderDialog(
                              leader: leader,
                              index: index,
                            );
                          },
                        ),
                      ),
                      DataCell(
                        IconButton(
                          tooltip: 'Supprimer',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteLeader(index),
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
    identifiantController.dispose();
    zoneController.dispose();
    responsabiliteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Créer leaders'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isSmallScreen ? 16 : 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gestion des leaders',
              style: TextStyle(
                color: Colors.red,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tableau responsive avec ajout, modification, suppression et duplication des leaders.',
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
                            'Leaders existants',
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
                        onPressed: () => openLeaderDialog(),
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter leader'),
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
                            'Leaders existants',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: () => openLeaderDialog(),
                        icon: const Icon(Icons.add),
                        label: const Text(
                          'Ajouter leader',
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
            leadersTable(),
          ],
        ),
      ),
    );
  }
}
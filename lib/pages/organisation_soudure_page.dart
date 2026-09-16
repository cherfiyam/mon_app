import 'package:flutter/material.dart';
import '../app_data.dart';

class OrganisationSoudurePage extends StatefulWidget {
  const OrganisationSoudurePage({super.key});

  @override
  State<OrganisationSoudurePage> createState() =>
      _OrganisationSoudurePageState();
}

class _OrganisationSoudurePageState extends State<OrganisationSoudurePage> {
  String ligne = '';
  String poste = '';
  String operateur = '';
  String epi = 'OK';
  String horaire = 'OK';

  final TextEditingController organisationController = TextEditingController();

  List<String> get lignes {
    final list = AppData.lignes
        .map((e) => e['nom'].toString())
        .toSet()
        .toList();
    return list.isEmpty ? ['Non définie'] : list;
  }

  List<String> get postes {
    final list = AppData.postes
        .where((p) => p['ligne'].toString() == ligne)
        .map((e) => e['nom'].toString())
        .toSet()
        .toList();

    if (list.isNotEmpty) return list;

    final all = AppData.postes.map((e) => e['nom'].toString()).toSet().toList();
    return all.isEmpty ? ['Non défini'] : all;
  }

  List<String> get personnes {
    final list = [
      ...AppData.leaders.map((e) => '${e['prenom']} ${e['nom']} - Leader'),
      ...AppData.operateurs.map((e) => '${e['prenom']} ${e['nom']} - Opérateur'),
      ...AppData.polyvalents.map((e) => '${e['prenom']} ${e['nom']} - Polyvalent'),
    ];

    return list.isEmpty ? ['Non défini'] : list;
  }

  @override
  void initState() {
    super.initState();
    ligne = lignes.first;
    poste = postes.first;
    operateur = personnes.first;
  }

  void ajouterAffectation() {
    setState(() {
      AppData.organisationSoudure.add({
        'ligne': ligne,
        'poste': poste,
        'operateur': operateur,
        'organisation': organisationController.text.trim().isEmpty
            ? '-'
            : organisationController.text.trim(),
        'epi': epi,
        'horaire': horaire,
      });

      organisationController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Affectation ajoutée à l’atelier Soudure'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void supprimer(int index) {
    setState(() {
      AppData.organisationSoudure.removeAt(index);
    });
  }

  void dupliquer(int index) {
    final copie = Map<String, dynamic>.from(AppData.organisationSoudure[index]);
    copie['operateur'] = '${copie['operateur']} copie';

    setState(() {
      AppData.organisationSoudure.insert(index + 1, copie);
    });
  }

  void modifier(int index) {
    final item = AppData.organisationSoudure[index];

    ligne = item['ligne'].toString();
    poste = item['poste'].toString();
    operateur = item['operateur'].toString();
    epi = item['epi'].toString();
    horaire = item['horaire'].toString();
    organisationController.text = item['organisation'].toString();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text(
              'Modifier affectation',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: 620,
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    dropdown(
                      value: ligne,
                      items: lignes,
                      label: 'Ligne',
                      onChanged: (v) {
                        setDialogState(() {
                          ligne = v;
                          poste = postes.first;
                        });
                      },
                    ),
                    dropdown(
                      value: poste,
                      items: postes,
                      label: 'Poste',
                      onChanged: (v) {
                        setDialogState(() => poste = v);
                      },
                    ),
                    dropdown(
                      value: operateur,
                      items: personnes,
                      label: 'Personne',
                      onChanged: (v) {
                        setDialogState(() => operateur = v);
                      },
                    ),
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: organisationController,
                        decoration: const InputDecoration(
                          labelText: 'Organisation',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    dropdown(
                      value: epi,
                      items: const ['OK', 'Non OK'],
                      label: 'EPI',
                      onChanged: (v) {
                        setDialogState(() => epi = v);
                      },
                    ),
                    dropdown(
                      value: horaire,
                      items: const ['OK', 'Non OK'],
                      label: 'Horaire',
                      onChanged: (v) {
                        setDialogState(() => horaire = v);
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  organisationController.clear();
                  Navigator.pop(context);
                },
                child: const Text('Annuler'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    AppData.organisationSoudure[index] = {
                      'ligne': ligne,
                      'poste': poste,
                      'operateur': operateur,
                      'organisation': organisationController.text.trim().isEmpty
                          ? '-'
                          : organisationController.text.trim(),
                      'epi': epi,
                      'horaire': horaire,
                    };
                  });

                  organisationController.clear();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.save),
                label: const Text('Modifier'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget dropdown({
    required String value,
    required List<String> items,
    required String label,
    required Function(String) onChanged,
  }) {
    final safeItems = items.isEmpty ? ['Non défini'] : items;
    final safeValue = safeItems.contains(value) ? value : safeItems.first;

    return SizedBox(
      width: 280,
      child: DropdownButtonFormField<String>(
        value: safeValue,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: safeItems
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }

  Widget badge(String text) {
    final color = text == 'OK' ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget formBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.red, width: 2),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          dropdown(
            value: ligne,
            items: lignes,
            label: 'Ligne',
            onChanged: (v) {
              setState(() {
                ligne = v;
                poste = postes.first;
              });
            },
          ),
          dropdown(
            value: poste,
            items: postes,
            label: 'Poste',
            onChanged: (v) => setState(() => poste = v),
          ),
          dropdown(
            value: operateur,
            items: personnes,
            label: 'Leader / Opérateur / Polyvalent',
            onChanged: (v) => setState(() => operateur = v),
          ),
          SizedBox(
            width: 280,
            child: TextField(
              controller: organisationController,
              decoration: const InputDecoration(
                labelText: 'Organisation',
                hintText: 'Formation, contrôle, adaptation...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          dropdown(
            value: epi,
            items: const ['OK', 'Non OK'],
            label: 'EPI',
            onChanged: (v) => setState(() => epi = v),
          ),
          dropdown(
            value: horaire,
            items: const ['OK', 'Non OK'],
            label: 'Horaire',
            onChanged: (v) => setState(() => horaire = v),
          ),
          SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              onPressed: ajouterAffectation,
              icon: const Icon(Icons.add),
              label: const Text('AFFECTER'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget tableBox() {
    final data = AppData.organisationSoudure
        .where((e) => e['ligne'].toString() == ligne)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
            DataColumn(label: Text('Ligne')),
            DataColumn(label: Text('Poste')),
            DataColumn(label: Text('Personne')),
            DataColumn(label: Text('Organisation')),
            DataColumn(label: Text('EPI')),
            DataColumn(label: Text('Horaire')),
            DataColumn(label: Text('Dupliquer')),
            DataColumn(label: Text('Modifier')),
            DataColumn(label: Text('Supprimer')),
          ],
          rows: List.generate(data.length, (i) {
            final item = data[i];
            final realIndex = AppData.organisationSoudure.indexOf(item);

            return DataRow(
              cells: [
                DataCell(Text(item['ligne'].toString())),
                DataCell(Text(item['poste'].toString())),
                DataCell(
                  Text(
                    item['operateur'].toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(Text(item['organisation'].toString())),
                DataCell(badge(item['epi'].toString())),
                DataCell(badge(item['horaire'].toString())),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.copy, color: Colors.blue),
                    onPressed: () => dupliquer(realIndex),
                  ),
                ),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    onPressed: () => modifier(realIndex),
                  ),
                ),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => supprimer(realIndex),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget statCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.black54)),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    organisationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final countLigne = AppData.organisationSoudure
        .where((e) => e['ligne'].toString() == ligne)
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Organisation Soudure'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Organisation atelier Soudure',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Affecter les leaders, opérateurs et polyvalents aux postes de soudure.',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 26),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                statCard(
                  'Ligne sélectionnée',
                  ligne,
                  Icons.alt_route,
                  Colors.blue,
                ),
                statCard(
                  'Affectations',
                  countLigne.toString(),
                  Icons.people,
                  Colors.green,
                ),
                statCard(
                  'Postes disponibles',
                  postes.length.toString(),
                  Icons.precision_manufacturing,
                  Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 28),
            formBox(),
            const SizedBox(height: 28),
            tableBox(),
          ],
        ),
      ),
    );
  }
  }
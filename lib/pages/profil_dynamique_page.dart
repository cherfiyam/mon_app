import 'package:flutter/material.dart';
import '../app_data.dart';

class ProfilDynamiquePage extends StatefulWidget {
  final String profil;

  const ProfilDynamiquePage({super.key, required this.profil});

  @override
  State<ProfilDynamiquePage> createState() => _ProfilDynamiquePageState();
}

class _ProfilDynamiquePageState extends State<ProfilDynamiquePage> {
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final secteurController = TextEditingController();
  final atelierController = TextEditingController();

  String statut = 'Actif';

  List<Map<String, dynamic>> get data {
    return AppData.profilsPersonnalises
        .where((e) => e['profil'] == widget.profil)
        .toList();
  }

  void ajouter() {
    if (nomController.text.trim().isEmpty ||
        prenomController.text.trim().isEmpty) return;

    setState(() {
      AppData.profilsPersonnalises.add({
        'profil': widget.profil,
        'nom': nomController.text.trim(),
        'prenom': prenomController.text.trim(),
        'secteur': secteurController.text.trim(),
        'atelier': atelierController.text.trim(),
        'statut': statut,
      });

      nomController.clear();
      prenomController.clear();
      secteurController.clear();
      atelierController.clear();
      statut = 'Actif';
    });
  }

  void supprimer(Map<String, dynamic> item) {
    setState(() {
      AppData.profilsPersonnalises.remove(item);
    });
  }

  Widget input(String label, TextEditingController controller) {
    return SizedBox(
      width: 260,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget badge(String text) {
    final color = text == 'Actif' ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    );
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    secteurController.dispose();
    atelierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = data;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text('Gestion ${widget.profil}'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.profil,
              style: const TextStyle(color: Colors.red, fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Ajouter les personnes de ce profil.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  input('Nom', nomController),
                  input('Prénom', prenomController),
                  input('Secteur', secteurController),
                  input('Atelier', atelierController),
                  SizedBox(
                    width: 260,
                    child: DropdownButtonFormField<String>(
                      value: statut,
                      decoration: const InputDecoration(
                        labelText: 'Statut',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Actif', child: Text('Actif')),
                        DropdownMenuItem(value: 'Inactif', child: Text('Inactif')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => statut = v);
                      },
                    ),
                  ),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: ajouter,
                      icon: const Icon(Icons.add),
                      label: const Text('AJOUTER'),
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Nom')),
                    DataColumn(label: Text('Prénom')),
                    DataColumn(label: Text('Secteur')),
                    DataColumn(label: Text('Atelier')),
                    DataColumn(label: Text('Statut')),
                    DataColumn(label: Text('Supprimer')),
                  ],
                  rows: list.map((e) {
                    return DataRow(
                      cells: [
                        DataCell(Text(e['nom'].toString())),
                        DataCell(Text(e['prenom'].toString())),
                        DataCell(Text(e['secteur'].toString())),
                        DataCell(Text(e['atelier'].toString())),
                        DataCell(badge(e['statut'].toString())),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => supprimer(e),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
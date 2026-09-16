import 'package:flutter/material.dart';
import '../app_data.dart';

class ProfilsPersonnalisesPage extends StatefulWidget {
  const ProfilsPersonnalisesPage({super.key});

  @override
  State<ProfilsPersonnalisesPage> createState() =>
      _ProfilsPersonnalisesPageState();
}

class _ProfilsPersonnalisesPageState extends State<ProfilsPersonnalisesPage> {
  final nomProfilController = TextEditingController();
  final matriculeController = TextEditingController();
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final secteurController = TextEditingController();
  final atelierController = TextEditingController();

  String statut = 'Actif';

  void ajouterProfil() {
    if (nomProfilController.text.trim().isEmpty ||
        nomController.text.trim().isEmpty ||
        prenomController.text.trim().isEmpty) {
      return;
    }

    setState(() {
      AppData.profilsPersonnalises.add({
        'profil': nomProfilController.text.trim(),
        'matricule': matriculeController.text.trim(),
        'nom': nomController.text.trim(),
        'prenom': prenomController.text.trim(),
        'secteur': secteurController.text.trim(),
        'atelier': atelierController.text.trim(),
        'statut': statut,
      });

      matriculeController.clear();
      nomController.clear();
      prenomController.clear();
      secteurController.clear();
      atelierController.clear();
    });
  }

  void supprimer(int index) {
    setState(() {
      AppData.profilsPersonnalises.removeAt(index);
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

  @override
  void dispose() {
    nomProfilController.dispose();
    matriculeController.dispose();
    nomController.dispose();
    prenomController.dispose();
    secteurController.dispose();
    atelierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Ajouter un profil'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Profils personnalisés',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Créer un nouveau profil : Formateur, Maintenance, Support technique...',
              style: TextStyle(color: Colors.black54),
            ),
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
                  input('Nom du profil', nomProfilController),
                  input('Matricule', matriculeController),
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
                      onPressed: ajouterProfil,
                      icon: const Icon(Icons.add),
                      label: const Text('AJOUTER PROFIL'),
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
                border: Border.all(color: Colors.black12),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Profil')),
                    DataColumn(label: Text('Matricule')),
                    DataColumn(label: Text('Nom')),
                    DataColumn(label: Text('Prénom')),
                    DataColumn(label: Text('Secteur')),
                    DataColumn(label: Text('Atelier')),
                    DataColumn(label: Text('Statut')),
                    DataColumn(label: Text('Supprimer')),
                  ],
                  rows: List.generate(AppData.profilsPersonnalises.length, (i) {
                    final p = AppData.profilsPersonnalises[i];

                    return DataRow(
                      cells: [
                        DataCell(Text(p['profil'].toString())),
                        DataCell(Text(p['matricule'].toString())),
                        DataCell(Text(p['nom'].toString())),
                        DataCell(Text(p['prenom'].toString())),
                        DataCell(Text(p['secteur'].toString())),
                        DataCell(Text(p['atelier'].toString())),
                        DataCell(badge(p['statut'].toString())),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => supprimer(i),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
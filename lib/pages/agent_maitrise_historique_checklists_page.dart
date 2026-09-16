import 'package:flutter/material.dart';
import '../app_data.dart';

class AgentMaitriseHistoriqueChecklistsPage extends StatefulWidget {
  const AgentMaitriseHistoriqueChecklistsPage({super.key});

  @override
  State<AgentMaitriseHistoriqueChecklistsPage> createState() =>
      _AgentMaitriseHistoriqueChecklistsPageState();
}

class _AgentMaitriseHistoriqueChecklistsPageState
    extends State<AgentMaitriseHistoriqueChecklistsPage> {
  String filtreStatut = 'Tous';
  String filtreOperateur = 'Tous';
  String recherche = '';

  List<String> get operateurs {
    final liste = AppData.historiqueChecklists
        .map((element) => (element['operateur'] ?? '').toString())
        .where((element) => element.isNotEmpty)
        .toSet()
        .toList();

    liste.sort();

    return ['Tous', ...liste];
  }

  List<Map<String, dynamic>> get historiqueFiltre {
    return AppData.historiqueChecklists.where((element) {
      final statut = (element['statut'] ?? '').toString();
      final operateur = (element['operateur'] ?? '').toString();
      final poste = (element['poste'] ?? '').toString();
      final checklist = (element['checklist'] ?? '').toString();

      final correspondStatut =
          filtreStatut == 'Tous' || statut == filtreStatut;

      final correspondOperateur =
          filtreOperateur == 'Tous' || operateur == filtreOperateur;

      final texte = recherche.trim().toLowerCase();

      final correspondRecherche = texte.isEmpty ||
          operateur.toLowerCase().contains(texte) ||
          poste.toLowerCase().contains(texte) ||
          checklist.toLowerCase().contains(texte);

      return correspondStatut &&
          correspondOperateur &&
          correspondRecherche;
    }).toList()
      ..sort((a, b) {
        final idA = int.tryParse((a['id'] ?? 0).toString()) ?? 0;
        final idB = int.tryParse((b['id'] ?? 0).toString()) ?? 0;
        return idB.compareTo(idA);
      });
  }

  int get nombreTotal => AppData.historiqueChecklists.length;

  int get nombreTerminees {
    return AppData.historiqueChecklists
        .where((element) => element['statut'] == 'Terminée')
        .length;
  }

  int get nombreAvecAnomalie {
    return AppData.historiqueChecklists
        .where((element) => element['statut'] == 'Avec anomalie')
        .length;
  }

  Widget kpiBox({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget statutBadge(String statut) {
    final avecAnomalie = statut == 'Avec anomalie';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: avecAnomalie ? Colors.orange : Colors.green,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        statut,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void afficherDetails(Map<String, dynamic> historique) {
    final details = List<Map<String, dynamic>>.from(
      historique['details'] ?? [],
    );

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(
            'Checklist n°${historique['id']}',
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: 850,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Opérateur : ${historique['operateur']}'),
                  Text('Date : ${historique['date']}'),
                  Text('Heure : ${historique['heure']}'),
                  Text('Atelier : ${historique['atelier']}'),
                  Text('Ligne : ${historique['ligne']}'),
                  Text('Poste : ${historique['poste']}'),
                  Text('Checklist : ${historique['checklist']}'),
                  Text(
                    'Nombre d’anomalies : '
                    '${historique['nombreAnomalies']}',
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Détails des contrôles',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (details.isEmpty)
                    const Text('Aucun détail disponible.')
                  else
                    ...details.map((detail) {
                      final conforme = detail['conforme'] == true;

                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: conforme
                              ? Colors.green.withOpacity(0.07)
                              : Colors.orange.withOpacity(0.09),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                conforme ? Colors.green : Colors.orange,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detail['controle'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              conforme
                                  ? 'Résultat : Conforme'
                                  : 'Résultat : Anomalie',
                            ),
                            Text(
                              'Valeur / observation : '
                              '${detail['valeur'] ?? ''}',
                            ),
                            if (!conforme)
                              Text(
                                'Commentaire : '
                                '${detail['commentaire'] ?? ''}',
                              ),
                            if ((detail['photo'] ?? '')
                                .toString()
                                .isNotEmpty)
                              Text(
                                'Photo : ${detail['photo']}',
                              ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  void supprimerHistorique(int indexOriginal) {
    setState(() {
      AppData.historiqueChecklists.removeAt(indexOriginal);
    });
  }

  Widget filtresBox() {
    final safeOperateur = operateurs.contains(filtreOperateur)
        ? filtreOperateur
        : 'Tous';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          SizedBox(
            width: 300,
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Rechercher',
                hintText: 'Opérateur, poste ou checklist',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  recherche = value;
                });
              },
            ),
          ),
          SizedBox(
            width: 230,
            child: DropdownButtonFormField<String>(
              value: filtreStatut,
              decoration: const InputDecoration(
                labelText: 'Statut',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Tous',
                  child: Text('Tous'),
                ),
                DropdownMenuItem(
                  value: 'Terminée',
                  child: Text('Terminée'),
                ),
                DropdownMenuItem(
                  value: 'Avec anomalie',
                  child: Text('Avec anomalie'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    filtreStatut = value;
                  });
                }
              },
            ),
          ),
          SizedBox(
            width: 280,
            child: DropdownButtonFormField<String>(
              value: safeOperateur,
              decoration: const InputDecoration(
                labelText: 'Opérateur',
                border: OutlineInputBorder(),
              ),
              items: operateurs.map((operateur) {
                return DropdownMenuItem(
                  value: operateur,
                  child: Text(operateur),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    filtreOperateur = value;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget historiqueTable() {
    final historique = historiqueFiltre;

    if (historique.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(45),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.black12),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.history_toggle_off,
              size: 60,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'Aucune checklist enregistrée.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 18,
              ),
            ),
          ],
        ),
      );
    }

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
            Colors.indigo.withOpacity(0.10),
          ),
          columns: const [
            DataColumn(label: Text('N°')),
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Heure')),
            DataColumn(label: Text('Opérateur')),
            DataColumn(label: Text('Atelier')),
            DataColumn(label: Text('Ligne')),
            DataColumn(label: Text('Poste')),
            DataColumn(label: Text('Checklist')),
            DataColumn(label: Text('Anomalies')),
            DataColumn(label: Text('Statut')),
            DataColumn(label: Text('Détails')),
            DataColumn(label: Text('Supprimer')),
          ],
          rows: historique.map((element) {
            final indexOriginal =
                AppData.historiqueChecklists.indexOf(element);

            return DataRow(
              cells: [
                DataCell(Text(element['id'].toString())),
                DataCell(Text(element['date'].toString())),
                DataCell(Text(element['heure'].toString())),
                DataCell(Text(element['operateur'].toString())),
                DataCell(Text(element['atelier'].toString())),
                DataCell(Text(element['ligne'].toString())),
                DataCell(Text(element['poste'].toString())),
                DataCell(Text(element['checklist'].toString())),
                DataCell(
                  Text(element['nombreAnomalies'].toString()),
                ),
                DataCell(
                  statutBadge(element['statut'].toString()),
                ),
                DataCell(
                  IconButton(
                    tooltip: 'Voir les détails',
                    onPressed: () => afficherDetails(element),
                    icon: const Icon(
                      Icons.visibility,
                      color: Colors.blue,
                    ),
                  ),
                ),
                DataCell(
                  IconButton(
                    tooltip: 'Supprimer',
                    onPressed: () =>
                        supprimerHistorique(indexOriginal),
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Agent de maîtrise - Suivi des checklists',
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Historique des checklists',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Consulter toutes les checklists réalisées par les opérateurs.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 26),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                kpiBox(
                  title: 'Total',
                  value: nombreTotal.toString(),
                  icon: Icons.checklist,
                  color: Colors.indigo,
                ),
                kpiBox(
                  title: 'Terminées',
                  value: nombreTerminees.toString(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                kpiBox(
                  title: 'Avec anomalie',
                  value: nombreAvecAnomalie.toString(),
                  icon: Icons.warning,
                  color: Colors.orange,
                ),
                kpiBox(
                  title: 'Compteur actuel',
                  value: AppData.compteurChecklist.toString(),
                  icon: Icons.numbers,
                  color: Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 24),
            filtresBox(),
            const SizedBox(height: 24),
            historiqueTable(),
          ],
        ),
      ),
    );
  }
}
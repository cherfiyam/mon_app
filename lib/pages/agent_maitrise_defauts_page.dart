import 'package:flutter/material.dart';
import '../app_data.dart';

class AgentMaitriseDefautsPage extends StatefulWidget {
  const AgentMaitriseDefautsPage({super.key});

  @override
  State<AgentMaitriseDefautsPage> createState() =>
      _AgentMaitriseDefautsPageState();
}

class _AgentMaitriseDefautsPageState
    extends State<AgentMaitriseDefautsPage> {
  String filtreStatut = 'Tous';
  String filtrePriorite = 'Toutes';
  String recherche = '';

  List<Map<String, dynamic>> get defautsFiltres {
    final resultat = AppData.defauts.where((defaut) {
      final statut = (defaut['statut'] ?? '').toString();
      final priorite = (defaut['priorite'] ?? '').toString();
      final operateur = (defaut['operateur'] ?? '').toString();
      final poste = (defaut['poste'] ?? '').toString();
      final controle = (defaut['controle'] ?? '').toString();

      final texteRecherche = recherche.trim().toLowerCase();

      final correspondStatut =
          filtreStatut == 'Tous' || statut == filtreStatut;

      final correspondPriorite =
          filtrePriorite == 'Toutes' ||
          priorite == filtrePriorite;

      final correspondRecherche =
          texteRecherche.isEmpty ||
          operateur.toLowerCase().contains(texteRecherche) ||
          poste.toLowerCase().contains(texteRecherche) ||
          controle.toLowerCase().contains(texteRecherche);

      return correspondStatut &&
          correspondPriorite &&
          correspondRecherche;
    }).toList();

    resultat.sort((a, b) {
      final idA =
          int.tryParse((a['id'] ?? 0).toString()) ?? 0;
      final idB =
          int.tryParse((b['id'] ?? 0).toString()) ?? 0;

      return idB.compareTo(idA);
    });

    return resultat;
  }

  int get totalDefauts => AppData.defauts.length;

  int get ouverts {
    return AppData.defauts.where((defaut) {
      return defaut['statut'] == 'Ouvert';
    }).length;
  }

  int get enCours {
    return AppData.defauts.where((defaut) {
      return defaut['statut'] == 'Pris en charge' ||
          defaut['statut'] == 'En cours de correction';
    }).length;
  }

  int get clotures {
    return AppData.defauts.where((defaut) {
      return defaut['statut'] == 'Clôturé';
    }).length;
  }

  Color couleurStatut(String statut) {
    switch (statut) {
      case 'Ouvert':
        return Colors.red;
      case 'Pris en charge':
        return Colors.orange;
      case 'En cours de correction':
        return Colors.blue;
      case 'Corrigé':
        return Colors.green;
      case 'Clôturé':
        return Colors.blueGrey;
      default:
        return Colors.grey;
    }
  }

  Color couleurPriorite(String priorite) {
    switch (priorite) {
      case 'Urgente':
        return Colors.red;
      case 'Moyenne':
        return Colors.orange;
      case 'Faible':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget badge(String texte, Color couleur) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: couleur,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        texte,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget kpiBox({
    required String titre,
    required String valeur,
    required IconData icon,
    required Color couleur,
  }) {
    return Container(
      width: 225,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: couleur.withOpacity(0.09),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: couleur),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: couleur,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 13),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titre,
                style: const TextStyle(
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                valeur,
                style: TextStyle(
                  color: couleur,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void ouvrirGestionDefaut(
    Map<String, dynamic> defaut,
  ) {
    String statut =
        (defaut['statut'] ?? 'Ouvert').toString();

    String priorite =
        (defaut['priorite'] ?? 'Urgente').toString();

    String responsable =
        (defaut['responsable'] ??
                'Leader et Agent de maîtrise')
            .toString();

    final decisionController = TextEditingController(
      text: (defaut['decision'] ?? '').toString(),
    );

    final actionController = TextEditingController(
      text: (defaut['actionCorrective'] ?? '').toString(),
    );

    final corrigeParController = TextEditingController(
      text: (defaut['corrigePar'] ?? '').toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
            context,
            setDialogState,
          ) {
            return AlertDialog(
              title: Text(
                'Gestion du défaut n°${defaut['id']}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 850,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      information(
                        'Opérateur',
                        defaut['operateur'],
                      ),
                      information(
                        'Date et heure',
                        '${defaut['date']} à ${defaut['heure']}',
                      ),
                      information(
                        'Atelier',
                        defaut['atelier'],
                      ),
                      information(
                        'Ligne',
                        defaut['ligne'],
                      ),
                      information(
                        'Poste',
                        defaut['poste'],
                      ),
                      information(
                        'Checklist',
                        defaut['checklist'],
                      ),
                      information(
                        'Contrôle en anomalie',
                        defaut['controle'],
                      ),
                      information(
                        'Valeur mesurée',
                        defaut['valeurMesuree'],
                      ),
                      information(
                        'Bonne condition',
                        defaut['bonneCondition'],
                      ),
                      information(
                        'Description',
                        defaut['description'],
                      ),
                      if ((defaut['photo'] ?? '')
                          .toString()
                          .isNotEmpty)
                        information(
                          'Photo',
                          defaut['photo'],
                        ),

                      const Divider(height: 32),

                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          SizedBox(
                            width: 260,
                            child:
                                DropdownButtonFormField<
                                    String>(
                              value: AppData
                                      .statutsDefaut
                                      .contains(statut)
                                  ? statut
                                  : 'Ouvert',
                              decoration:
                                  const InputDecoration(
                                labelText: 'Statut',
                                border:
                                    OutlineInputBorder(),
                              ),
                              items: AppData.statutsDefaut
                                  .map((element) {
                                return DropdownMenuItem(
                                  value: element,
                                  child: Text(element),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() {
                                    statut = value;
                                  });
                                }
                              },
                            ),
                          ),
                          SizedBox(
                            width: 260,
                            child:
                                DropdownButtonFormField<
                                    String>(
                              value: AppData
                                      .prioritesDefaut
                                      .contains(priorite)
                                  ? priorite
                                  : 'Urgente',
                              decoration:
                                  const InputDecoration(
                                labelText: 'Priorité',
                                border:
                                    OutlineInputBorder(),
                              ),
                              items: AppData
                                  .prioritesDefaut
                                  .map((element) {
                                return DropdownMenuItem(
                                  value: element,
                                  child: Text(element),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() {
                                    priorite = value;
                                  });
                                }
                              },
                            ),
                          ),
                          SizedBox(
                            width: 300,
                            child:
                                DropdownButtonFormField<
                                    String>(
                              value: AppData
                                      .responsablesDefaut
                                      .contains(
                                        responsable,
                                      )
                                  ? responsable
                                  : 'Agent de maîtrise',
                              decoration:
                                  const InputDecoration(
                                labelText:
                                    'Affecter à',
                                border:
                                    OutlineInputBorder(),
                              ),
                              items: AppData
                                  .responsablesDefaut
                                  .map((element) {
                                return DropdownMenuItem(
                                  value: element,
                                  child: Text(element),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() {
                                    responsable = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: decisionController,
                        maxLines: 2,
                        decoration:
                            const InputDecoration(
                          labelText:
                              'Décision de l’Agent de maîtrise',
                          hintText:
                              'Exemple : arrêt de la machine et intervention maintenance',
                          prefixIcon:
                              Icon(Icons.gavel),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: actionController,
                        maxLines: 3,
                        decoration:
                            const InputDecoration(
                          labelText:
                              'Action corrective',
                          hintText:
                              'Décrire la correction réalisée',
                          prefixIcon:
                              Icon(Icons.build),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: corrigeParController,
                        decoration:
                            const InputDecoration(
                          labelText:
                              'Correction réalisée par',
                          hintText:
                              'Leader, technicien, maintenance...',
                          prefixIcon:
                              Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Annuler'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    final maintenant =
                        DateTime.now();

                    final dateCloture =
                        '${maintenant.day.toString().padLeft(2, '0')}/'
                        '${maintenant.month.toString().padLeft(2, '0')}/'
                        '${maintenant.year}';

                    final heureCloture =
                        '${maintenant.hour.toString().padLeft(2, '0')}:'
                        '${maintenant.minute.toString().padLeft(2, '0')}';

                    setState(() {
                      defaut['statut'] = statut;
                      defaut['priorite'] = priorite;
                      defaut['responsable'] =
                          responsable;
                      defaut['decision'] =
                          decisionController.text.trim();
                      defaut['actionCorrective'] =
                          actionController.text.trim();
                      defaut['corrigePar'] =
                          corrigeParController.text
                              .trim();

                      if (statut == 'Corrigé' ||
                          statut == 'Clôturé') {
                        defaut['dateCloture'] =
                            dateCloture;
                        defaut['heureCloture'] =
                            heureCloture;
                      }
                    });

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Le défaut a été mis à jour.',
                        ),
                        backgroundColor:
                            Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.save),
                  label: const Text(
                    'Enregistrer la décision',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.indigo,
                    foregroundColor:
                        Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget information(
    String titre,
    dynamic valeur,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 15,
          ),
          children: [
            TextSpan(
              text: '$titre : ',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: (valeur ?? '').toString(),
            ),
          ],
        ),
      ),
    );
  }

  Widget filtresBox() {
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
            width: 320,
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Rechercher',
                hintText:
                    'Opérateur, poste ou contrôle',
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
            width: 250,
            child: DropdownButtonFormField<String>(
              value: filtreStatut,
              decoration: const InputDecoration(
                labelText: 'Statut',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: 'Tous',
                  child: Text('Tous'),
                ),
                ...AppData.statutsDefaut.map(
                  (statut) {
                    return DropdownMenuItem(
                      value: statut,
                      child: Text(statut),
                    );
                  },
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
            width: 250,
            child: DropdownButtonFormField<String>(
              value: filtrePriorite,
              decoration: const InputDecoration(
                labelText: 'Priorité',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: 'Toutes',
                  child: Text('Toutes'),
                ),
                ...AppData.prioritesDefaut.map(
                  (priorite) {
                    return DropdownMenuItem(
                      value: priorite,
                      child: Text(priorite),
                    );
                  },
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    filtrePriorite = value;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget tableauDefauts() {
    final liste = defautsFiltres;

    if (liste.isEmpty) {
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
              Icons.check_circle_outline,
              color: Colors.green,
              size: 65,
            ),
            SizedBox(height: 12),
            Text(
              'Aucun défaut trouvé.',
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
          headingRowColor:
              WidgetStateProperty.all(
            Colors.red.withOpacity(0.09),
          ),
          columns: const [
            DataColumn(label: Text('N°')),
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Heure')),
            DataColumn(label: Text('Opérateur')),
            DataColumn(label: Text('Atelier')),
            DataColumn(label: Text('Ligne')),
            DataColumn(label: Text('Poste')),
            DataColumn(label: Text('Contrôle')),
            DataColumn(label: Text('Priorité')),
            DataColumn(label: Text('Statut')),
            DataColumn(label: Text('Responsable')),
            DataColumn(label: Text('Gérer')),
          ],
          rows: liste.map((defaut) {
            final statut =
                (defaut['statut'] ?? '').toString();

            final priorite =
                (defaut['priorite'] ?? '').toString();

            return DataRow(
              color: WidgetStateProperty.resolveWith(
                (states) {
                  if (statut == 'Ouvert') {
                    return Colors.red.withOpacity(0.03);
                  }

                  return null;
                },
              ),
              cells: [
                DataCell(
                  Text(defaut['id'].toString()),
                ),
                DataCell(
                  Text(defaut['date'].toString()),
                ),
                DataCell(
                  Text(defaut['heure'].toString()),
                ),
                DataCell(
                  Text(
                    defaut['operateur'].toString(),
                  ),
                ),
                DataCell(
                  Text(
                    defaut['atelier'].toString(),
                  ),
                ),
                DataCell(
                  Text(defaut['ligne'].toString()),
                ),
                DataCell(
                  Text(defaut['poste'].toString()),
                ),
                DataCell(
                  SizedBox(
                    width: 260,
                    child: Text(
                      defaut['controle'].toString(),
                    ),
                  ),
                ),
                DataCell(
                  badge(
                    priorite,
                    couleurPriorite(priorite),
                  ),
                ),
                DataCell(
                  badge(
                    statut,
                    couleurStatut(statut),
                  ),
                ),
                DataCell(
                  Text(
                    defaut['responsable']
                        .toString(),
                  ),
                ),
                DataCell(
                  IconButton(
                    tooltip:
                        'Gérer le défaut',
                    onPressed: () {
                      ouvrirGestionDefaut(defaut);
                    },
                    icon: const Icon(
                      Icons.manage_search,
                      color: Colors.indigo,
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
          'Agent de maîtrise - Défauts',
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Gestion des défauts',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Consulter les défauts détectés, prendre une décision, affecter une intervention et clôturer les corrections.',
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
                  titre: 'Total',
                  valeur: totalDefauts.toString(),
                  icon: Icons.report_problem,
                  couleur: Colors.indigo,
                ),
                kpiBox(
                  titre: 'Ouverts',
                  valeur: ouverts.toString(),
                  icon: Icons.warning,
                  couleur: Colors.red,
                ),
                kpiBox(
                  titre: 'En cours',
                  valeur: enCours.toString(),
                  icon: Icons.build_circle,
                  couleur: Colors.orange,
                ),
                kpiBox(
                  titre: 'Clôturés',
                  valeur: clotures.toString(),
                  icon: Icons.check_circle,
                  couleur: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 24),
            filtresBox(),
            const SizedBox(height: 24),
            tableauDefauts(),
          ],
        ),
      ),
    );
  }
}

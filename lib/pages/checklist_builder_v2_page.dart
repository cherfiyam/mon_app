import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_data.dart';

class ChecklistBuilderV2Page extends StatefulWidget {
  const ChecklistBuilderV2Page({super.key});

  @override
  State<ChecklistBuilderV2Page> createState() => _ChecklistBuilderV2PageState();
}

class _ChecklistBuilderV2PageState extends State<ChecklistBuilderV2Page> {
  final nomChecklistController = TextEditingController();
  final secteurController = TextEditingController();
  final typeControleController =
      TextEditingController(text: 'Vérification visuelle');
  final machineController = TextEditingController();
  final pointController = TextEditingController();
  final bonneConditionController = TextEditingController();
  final methodeController = TextEditingController();
  final photoController = TextEditingController();
  final commentaireController = TextEditingController();

  String atelier = 'Soudure';
  String zone = '';
  String ligne = '';
  String poste = '';
  String leader = '';
  String operateur = '';

  final List<Map<String, dynamic>> sousTitres = [];
  final List<Map<String, dynamic>> pointsControle = [];
  final List<Map<String, dynamic>> operateursAffectes = [];

  List<String> get zones {
    final list =
        AppData.zones.map((e) => e['nom'].toString()).toSet().toList();

    return list.isEmpty ? ['Non définie'] : list;
  }

  List<String> get lignes {
    final list = AppData.lignes
        .where((e) => e['zone'].toString() == zone)
        .map((e) => e['nom'].toString())
        .toSet()
        .toList();

    if (list.isNotEmpty) return list;

    final all =
        AppData.lignes.map((e) => e['nom'].toString()).toSet().toList();

    return all.isEmpty ? ['Non définie'] : all;
  }

  List<String> get postes {
    final list = AppData.postes
        .where((e) => e['ligne'].toString() == ligne)
        .map((e) => e['nom'].toString())
        .toSet()
        .toList();

    if (list.isNotEmpty) return list;

    final all =
        AppData.postes.map((e) => e['nom'].toString()).toSet().toList();

    return all.isEmpty ? ['Non défini'] : all;
  }

  List<String> get leaders {
    final list = AppData.leaders
        .map((e) {
          return '${e['prenom'] ?? ''} ${e['nom'] ?? ''}'.trim();
        })
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    return list.isEmpty ? ['Aucun leader'] : list;
  }

  List<String> get operateurs {
    final list = AppData.operateurs
        .map((e) {
          return '${e['matricule']} - ${e['prenom'] ?? ''} ${e['nom'] ?? ''}'
              .trim();
        })
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();

    return list.isEmpty ? ['Aucun opérateur'] : list;
  }

  @override
  void initState() {
    super.initState();

    zone = zones.first;
    ligne = lignes.first;
    poste = postes.first;
    leader = leaders.first;
    operateur = operateurs.first;
  }

  Widget fieldBox(Widget child) {
    return SizedBox(
      width: 280,
      child: child,
    );
  }

  Widget dropdown({
    required String value,
    required List<String> items,
    required String label,
    required Function(String) onChanged,
  }) {
    final safeValue = items.contains(value) ? value : items.first;

    return fieldBox(
      DropdownButtonFormField<String>(
        value: safeValue,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: items.map((e) {
          return DropdownMenuItem(
            value: e,
            child: Text(e),
          );
        }).toList(),
        onChanged: (v) {
          if (v != null) {
            onChanged(v);
          }
        },
      ),
    );
  }

  void ajouterOperateur() {
    if (operateur == 'Aucun opérateur') return;

    final existe = operateursAffectes.any(
      (e) => e['nom'] == operateur,
    );

    if (existe) return;

    setState(() {
      operateursAffectes.add({
        'nom': operateur,
        'statut': 'À faire',
      });
    });
  }

  void supprimerOperateur(int index) {
    setState(() {
      operateursAffectes.removeAt(index);
    });
  }

  // ============================================================
  // PHOTO
  // Compatible Android + Web
  // ============================================================

  Future<void> choisirPhoto() async {
    final picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (image == null) {
        return;
      }

      final Uint8List bytes = await image.readAsBytes();

      final extension = image.name.contains('.')
          ? image.name.split('.').last.toLowerCase()
          : 'jpeg';

      final dataUrl =
          'data:image/$extension;base64,${base64Encode(bytes)}';

      if (!mounted) return;

      setState(() {
        photoController.text = dataUrl;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo ajoutée avec succès.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Impossible de sélectionner la photo : $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void ajouterPointControle() {
    if (secteurController.text.trim().isEmpty ||
        pointController.text.trim().isEmpty ||
        bonneConditionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Remplir au minimum : secteur, élément à contrôler et critère attendu.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    setState(() {
      pointsControle.add({
        'numero': pointsControle.length + 1,
        'secteur': secteurController.text.trim(),
        'machine': machineController.text.trim(),
        'point': pointController.text.trim(),
        'typeControle': typeControleController.text.trim(),
        'bonneCondition': bonneConditionController.text.trim(),
        'methode': typeControleController.text.trim(),
        'photo': photoController.text.trim(),
        'commentaire': commentaireController.text.trim(),
      });

      secteurController.clear();
      machineController.clear();
      pointController.clear();
      bonneConditionController.clear();
      photoController.clear();
      commentaireController.clear();

      typeControleController.text = 'Vérification visuelle';
    });
  }

  void supprimerPointControle(int index) {
    setState(() {
      pointsControle.removeAt(index);

      for (int i = 0; i < pointsControle.length; i++) {
        pointsControle[i]['numero'] = i + 1;
      }
    });
  }

  void enregistrerChecklist() {
    if (nomChecklistController.text.trim().isEmpty ||
        pointsControle.isEmpty ||
        operateursAffectes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Remplir le nom, ajouter au moins un point de contrôle et affecter au moins un opérateur.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    final elements = <String>[];

    final groupes =
        <String, List<Map<String, dynamic>>>{};

    for (final point in pointsControle) {
      final secteur = point['secteur'].toString();

      groupes.putIfAbsent(
        secteur,
        () => [],
      );

      groupes[secteur]!.add(
        Map<String, dynamic>.from(point),
      );

      elements.add(
        '${point['secteur']} | '
        '${point['point']} | '
        '${point['typeControle']} | '
        '${point['bonneCondition']}',
      );
    }

    final sousTitresEnregistres =
        groupes.entries.map((entry) {
      return {
        'titre': entry.key,
        'conditions': entry.value,
      };
    }).toList();

    setState(() {
      AppData.checklistsDynamiques.add({
        'version': 'v5',

        // =====================================================
        // IMPORTANT :
        // LA CHECKLIST EST CRÉÉE PAR L'AGENT DE MAÎTRISE
        // =====================================================
        'creePar': 'Agent de maîtrise',
        'creeParRole': 'Agent de maîtrise',

        'nom': nomChecklistController.text.trim(),

        'atelier': atelier,
        'zone': zone,
        'ligne': ligne,
        'poste': poste,
        'leader': leader,

        // Opérateurs qui doivent réaliser cette checklist
        'operateursAffectes':
            List<Map<String, dynamic>>.from(
          operateursAffectes,
        ),

        'sousTitres': sousTitresEnregistres,

        'pointsControle':
            List<Map<String, dynamic>>.from(
          pointsControle,
        ),

        'type': 'Checklist machine',

        'elements': elements,

        'nombreTotal':
            operateursAffectes.length,
      });

      nomChecklistController.clear();
      secteurController.clear();
      machineController.clear();
      pointController.clear();
      bonneConditionController.clear();
      methodeController.clear();
      photoController.clear();
      commentaireController.clear();

      pointsControle.clear();
      sousTitres.clear();
      operateursAffectes.clear();

      typeControleController.text =
          'Vérification visuelle';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Checklist enregistrée avec les points de contrôle.',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget infoGeneraleBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.red,
          width: 2,
        ),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          fieldBox(
            TextField(
              controller: nomChecklistController,
              decoration: const InputDecoration(
                labelText: 'Nom checklist',
                hintText:
                    'Ex : Checklist sécurité / Machine',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          dropdown(
            value: atelier,
            items: const [
              'Soudure',
              'Injection plastique',
              'Peinture',
              'Assemblage',
            ],
            label: 'Atelier',
            onChanged: (v) {
              setState(() {
                atelier = v;
              });
            },
          ),
          dropdown(
            value: zone,
            items: zones,
            label: 'Zone',
            onChanged: (v) {
              setState(() {
                zone = v;
                ligne = lignes.first;
                poste = postes.first;
              });
            },
          ),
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
            onChanged: (v) {
              setState(() {
                poste = v;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget affectationBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Affectation leader et opérateurs',
            style: TextStyle(
              color: Colors.red,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              dropdown(
                value: leader,
                items: leaders,
                label: 'Affecter au leader',
                onChanged: (v) {
                  setState(() {
                    leader = v;
                  });
                },
              ),
              dropdown(
                value: operateur,
                items: operateurs,
                label: 'Affecter opérateur',
                onChanged: (v) {
                  setState(() {
                    operateur = v;
                  });
                },
              ),
              SizedBox(
                width: 280,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: ajouterOperateur,
                  icon: const Icon(
                    Icons.person_add,
                  ),
                  label: const Text(
                    'AJOUTER OPÉRATEUR',
                  ),
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (operateursAffectes.isEmpty)
            const Text(
              'Aucun opérateur affecté.',
              style: TextStyle(
                color: Colors.black54,
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(
                operateursAffectes.length,
                (index) {
                  final op =
                      operateursAffectes[index];

                  return Chip(
                    label: Text(
                      op['nom'].toString(),
                    ),
                    avatar: const Icon(
                      Icons.person,
                      size: 18,
                    ),
                    deleteIcon: const Icon(
                      Icons.close,
                    ),
                    onDeleted: () =>
                        supprimerOperateur(index),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget sousTitresBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.black12,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Points de contrôle',
            style: TextStyle(
              color: Colors.red,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ajoutez chaque point à contrôler : secteur, équipement, élément, type de contrôle, critère attendu, photo et commentaire.',
            style: TextStyle(
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 18),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FA),
              borderRadius:
                  BorderRadius.circular(16),
              border: Border.all(
                color: Colors.black12,
              ),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                fieldBox(
                  TextField(
                    controller:
                        secteurController,
                    decoration:
                        const InputDecoration(
                      labelText: 'Secteur',
                      hintText:
                          'Ex : Sécurité',
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),
                fieldBox(
                  TextField(
                    controller:
                        machineController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Équipement',
                      hintText:
                          'Ex : Récipient',
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),
                fieldBox(
                  TextField(
                    controller:
                        pointController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Élément à contrôler',
                      hintText:
                          'Ex : 3 vis de fermeture',
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),
                fieldBox(
                  DropdownButtonFormField<
                      String>(
                    value:
                        typeControleController
                            .text,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Type de contrôle',
                      border:
                          OutlineInputBorder(),
                    ),
                    items: const [
                      'Vérification visuelle',
                      'Mesure',
                      'Fonctionnel',
                      'Documentaire',
                      'Présence / absence',
                    ]
                        .map(
                          (e) =>
                              DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          typeControleController
                              .text = v;
                        });
                      }
                    },
                  ),
                ),
                fieldBox(
                  TextField(
                    controller:
                        bonneConditionController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Critère attendu',
                      hintText:
                          'Ex : 3 vis présentes et correctement serrées',
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),

                // PHOTO
                fieldBox(
                  SizedBox(
                    height: 56,
                    child:
                        OutlinedButton.icon(
                      onPressed:
                          choisirPhoto,
                      icon: const Icon(
                        Icons.add_a_photo,
                      ),
                      label: Text(
                        photoController
                                .text
                                .trim()
                                .isEmpty
                            ? 'AJOUTER UNE PHOTO'
                            : 'PHOTO AJOUTÉE',
                      ),
                    ),
                  ),
                ),

                fieldBox(
                  TextField(
                    controller:
                        commentaireController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Commentaire',
                      hintText:
                          'Ex : déclarer anomalie si non conforme',
                      border:
                          OutlineInputBorder(),
                    ),
                  ),
                ),

                SizedBox(
                  width: 280,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed:
                        ajouterPointControle,
                    icon: const Icon(
                      Icons.add,
                    ),
                    label: const Text(
                      'AJOUTER LE POINT',
                      textAlign:
                          TextAlign.center,
                    ),
                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.green,
                      foregroundColor:
                          Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          if (pointsControle.isEmpty)
            const Text(
              'Aucun point de contrôle ajouté.',
              style: TextStyle(
                color: Colors.black54,
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection:
                  Axis.horizontal,
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(
                  Colors.red.withOpacity(0.10),
                ),
                columns: const [
                  DataColumn(
                    label: Text('N°'),
                  ),
                  DataColumn(
                    label: Text('Secteur'),
                  ),
                  DataColumn(
                    label: Text('Équipement'),
                  ),
                  DataColumn(
                    label: Text(
                      'Élément à contrôler',
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Type de contrôle',
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Critère attendu',
                    ),
                  ),
                  DataColumn(
                    label: Text('Photo'),
                  ),
                  DataColumn(
                    label: Text(
                      'Commentaire',
                    ),
                  ),
                  DataColumn(
                    label: Text('Supprimer'),
                  ),
                ],
                rows: List.generate(
                  pointsControle.length,
                  (index) {
                    final p =
                        pointsControle[index];

                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            p['numero']
                                .toString(),
                          ),
                        ),
                        DataCell(
                          Text(
                            p['secteur']
                                .toString(),
                          ),
                        ),
                        DataCell(
                          Text(
                            p['machine']
                                .toString(),
                          ),
                        ),
                        DataCell(
                          Text(
                            p['point']
                                .toString(),
                          ),
                        ),
                        DataCell(
                          Text(
                            p['typeControle']
                                .toString(),
                          ),
                        ),
                        DataCell(
                          Text(
                            p['bonneCondition']
                                .toString(),
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),

                        // Aperçu photo
                        DataCell(
                          _photoCell(
                            p['photo']
                                .toString(),
                          ),
                        ),

                        DataCell(
                          Text(
                            p['commentaire']
                                .toString(),
                          ),
                        ),
                        DataCell(
                          IconButton(
                            tooltip:
                                'Supprimer',
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () =>
                                supprimerPointControle(
                              index,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _photoCell(String photo) {
    if (photo.trim().isEmpty) {
      return const Icon(
        Icons.photo_outlined,
        color: Colors.black38,
      );
    }

    try {
      final parts = photo.split(',');

      if (parts.length < 2) {
        return const Icon(
          Icons.photo,
          color: Colors.blue,
        );
      }

      final bytes =
          base64Decode(parts.last);

      return ClipRRect(
        borderRadius:
            BorderRadius.circular(6),
        child: Image.memory(
          bytes,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder:
              (context, error, stackTrace) {
            return const Icon(
              Icons.broken_image,
              color: Colors.red,
            );
          },
        ),
      );
    } catch (_) {
      return const Icon(
        Icons.broken_image,
        color: Colors.red,
      );
    }
  }

  Widget savedTable() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color: Colors.black12,
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection:
            Axis.horizontal,
        child: DataTable(
          headingRowColor:
              WidgetStateProperty.all(
            Colors.green.withOpacity(0.10),
          ),
          columns: const [
            DataColumn(
              label: Text('Nom'),
            ),
            DataColumn(
              label: Text('Créée par'),
            ),
            DataColumn(
              label: Text('Atelier'),
            ),
            DataColumn(
              label: Text('Zone'),
            ),
            DataColumn(
              label: Text('Ligne'),
            ),
            DataColumn(
              label: Text('Poste'),
            ),
            DataColumn(
              label: Text('Leader'),
            ),
            DataColumn(
              label: Text('Opérateurs'),
            ),
            DataColumn(
              label: Text(
                'Points de contrôle',
              ),
            ),
            DataColumn(
              label: Text('Modifier'),
            ),
            DataColumn(
              label: Text('Supprimer'),
            ),
          ],
          rows: List.generate(
            AppData.checklistsDynamiques
                .length,
            (index) {
              final c =
                  AppData.checklistsDynamiques[
                      index];

              final ops =
                  List<Map<String, dynamic>>.from(
                c['operateursAffectes'] ?? [],
              );

              final pts =
                  List<Map<String, dynamic>>.from(
                c['pointsControle'] ?? [],
              );

              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      c['nom'].toString(),
                    ),
                  ),

                  // IMPORTANT :
                  // affichage de l'auteur
                  DataCell(
                    Text(
                      c['creePar'] ??
                          'Agent de maîtrise',
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ),

                  DataCell(
                    Text(
                      c['atelier']
                          .toString(),
                    ),
                  ),
                  DataCell(
                    Text(
                      c['zone'].toString(),
                    ),
                  ),
                  DataCell(
                    Text(
                      c['ligne'].toString(),
                    ),
                  ),
                  DataCell(
                    Text(
                      c['poste'].toString(),
                    ),
                  ),
                  DataCell(
                    Text(
                      c['leader'].toString(),
                    ),
                  ),
                  DataCell(
                    Text(
                      '${ops.length}',
                    ),
                  ),
                  DataCell(
                    Text(
                      '${pts.length}',
                    ),
                  ),
                  DataCell(
                    IconButton(
                      tooltip: 'Modifier',
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.blue,
                      ),
                      onPressed: () {
                        ScaffoldMessenger
                                .of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              'La modification sera ajoutée dans une prochaine étape.',
                            ),
                            backgroundColor:
                                Colors.blue,
                          ),
                        );
                      },
                    ),
                  ),
                  DataCell(
                    IconButton(
                      tooltip: 'Supprimer',
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          AppData
                              .checklistsDynamiques
                              .removeAt(index);
                        });
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nomChecklistController.dispose();
    secteurController.dispose();
    typeControleController.dispose();
    machineController.dispose();
    pointController.dispose();
    bonneConditionController.dispose();
    methodeController.dispose();
    photoController.dispose();
    commentaireController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total =
        AppData.checklistsDynamiques.length;

    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Création Checklists V2',
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Création des checklists',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Atelier, zone, ligne, poste, leader, opérateurs et points de contrôle. Total : $total',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 28),

            infoGeneraleBox(),

            const SizedBox(height: 24),

            affectationBox(),

            const SizedBox(height: 24),

            sousTitresBox(),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed:
                    enregistrerChecklist,
                icon: const Icon(
                  Icons.save,
                ),
                label: const Text(
                  'ENREGISTRER LA CHECKLIST',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.green,
                  foregroundColor:
                      Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 28),

            savedTable(),
          ],
        ),
      ),
    );
  }
}
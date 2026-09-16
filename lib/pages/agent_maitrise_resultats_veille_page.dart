import 'package:flutter/material.dart';

import '../app_data.dart';

class AgentMaitriseResultatsVeillePage extends StatefulWidget {
  const AgentMaitriseResultatsVeillePage({
    super.key,
  });

  @override
  State<AgentMaitriseResultatsVeillePage> createState() =>
      _AgentMaitriseResultatsVeillePageState();
}

class _AgentMaitriseResultatsVeillePageState
    extends State<AgentMaitriseResultatsVeillePage> {
  final TextEditingController objectifController =
      TextEditingController();

  final TextEditingController productionController =
      TextEditingController();

  final TextEditingController quantiteController =
      TextEditingController();

  final TextEditingController qualiteController =
      TextEditingController();

  final TextEditingController commentaireController =
      TextEditingController();

  String atelierSelectionne = 'Peinture';
  String ligneSelectionnee = 'Ligne B';
  String equipeSelectionnee = 'Matin';

  bool enregistrementEnCours = false;

  final List<String> ateliers = [
    'Peinture',
    'Soudure',
    'Assemblage',
    'Injection plastique',
  ];

  final Map<String, List<String>> lignesParAtelier = {
    'Peinture': [
      'Ligne B',
      'Presse 1000T',
      'Presse 1800T',
    ],
    'Soudure': [
      'Ligne A',
      'Ligne E CDC 316',
      'Robot 1',
    ],
    'Assemblage': [
      'Zone E - CDC 316',
      'Zone E - CDC 317',
      'Zone F - CDC 320',
    ],
    'Injection plastique': [
      'Ligne Injection 1',
      'Ligne Injection 2',
    ],
  };

  final List<String> equipes = [
    'Matin',
    'Après-midi',
    'Nuit',
  ];

  List<String> get lignesDisponibles {
    return lignesParAtelier[atelierSelectionne] ?? [];
  }

  String formaterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String formaterHeure(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  double? convertirNombre(String valeur) {
    return double.tryParse(
      valeur.trim().replaceAll(',', '.'),
    );
  }

  String afficherNombre(dynamic valeur) {
    if (valeur == null) {
      return '0';
    }

    if (valeur is num && valeur == valeur.roundToDouble()) {
      return valeur.toInt().toString();
    }

    return valeur.toString();
  }

  void afficherMessage(
    String message,
    Color couleur,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: couleur,
      ),
    );
  }

  void viderFormulaire() {
    objectifController.clear();
    productionController.clear();
    quantiteController.clear();
    qualiteController.clear();
    commentaireController.clear();
  }

  void enregistrerResultats() {
    final objectif = convertirNombre(objectifController.text);
    final production = convertirNombre(productionController.text);
    final quantite = convertirNombre(quantiteController.text);
    final qualite = convertirNombre(qualiteController.text);

    if (objectif == null ||
        production == null ||
        quantite == null ||
        qualite == null) {
      afficherMessage(
        'Veuillez renseigner correctement toutes les valeurs.',
        Colors.red,
      );
      return;
    }

    if (objectif < 0 || production < 0 || quantite < 0) {
      afficherMessage(
        'Les valeurs ne peuvent pas être négatives.',
        Colors.orange,
      );
      return;
    }

    if (qualite < 0 || qualite > 100) {
      afficherMessage(
        'La qualité doit être comprise entre 0 et 100 %.',
        Colors.orange,
      );
      return;
    }

    if (quantite > production) {
      afficherMessage(
        'La quantité conforme ne peut pas dépasser la production réalisée.',
        Colors.orange,
      );
      return;
    }

    setState(() => enregistrementEnCours = true);

    final feuille = AppData.creerFeuilleReunion(
      atelier: atelierSelectionne,
      ligne: ligneSelectionnee,
      equipe: equipeSelectionnee,
      objectif: objectif,
      production: production,
      quantite: quantite,
      qualite: qualite,
      commentaireAgent: commentaireController.text,
    );

    setState(() => enregistrementEnCours = false);
    viderFormulaire();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 30),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Feuille créée',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'La feuille ${feuille['numero']} a été créée.\n\n'
            'Elle est envoyée automatiquement au Leader.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void supprimerResultat(Map<String, dynamic> feuille) {
    final statut = (feuille['statut'] ?? '').toString();

    if (statut == AppData.statutEnCours ||
        statut == AppData.statutTerminee) {
      afficherMessage(
        'Cette feuille est déjà prise en charge par le Leader.',
        Colors.orange,
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Supprimer la feuille',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Voulez-vous vraiment supprimer ${feuille['numero']} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                setState(() => AppData.supprimerFeuille(feuille));
                Navigator.pop(dialogContext);
                afficherMessage('La feuille a été supprimée.', Colors.red);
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

  void archiverFeuille(Map<String, dynamic> feuille) {
    setState(() => AppData.archiverFeuille(feuille));
    afficherMessage('La feuille a été archivée.', Colors.blueGrey);
  }

  Widget champNombre({
    required TextEditingController controller,
    required String titre,
    required String exemple,
    required IconData icon,
    required Color couleur,
    String? suffixe,
  }) {
    return SizedBox(
      width: 270,
      child: TextField(
        controller: controller,
        keyboardType:
            const TextInputType.numberWithOptions(
          decimal: true,
        ),
        decoration: InputDecoration(
          labelText: titre,
          hintText: exemple,
          suffixText: suffixe,
          prefixIcon: Icon(
            icon,
            color: couleur,
          ),
          border: const OutlineInputBorder(),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: couleur,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget informationBox({
    required String titre,
    required String valeur,
    required IconData icon,
    required Color couleur,
  }) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: couleur.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: couleur,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: couleur,
            child: Icon(
              icon,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  valeur,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: couleur,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget historiqueSaisies() {
    if (AppData.reunionsMatinales.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(35),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.black12,
          ),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.history,
              color: Colors.black38,
              size: 55,
            ),
            SizedBox(height: 12),
            Text(
              'Aucune feuille de réunion créée.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 17,
              ),
            ),
          ],
        ),
      );
    }

    final liste =
        AppData.reunionsMatinales.reversed.toList();

    return Column(
      children: liste.map((resultat) {
        final commentaire =
            (resultat['commentaireAgent'] ?? '')
                .toString();

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.black12,
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.brown,
                    child: Icon(
                      Icons.history,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      (resultat['numero'] ?? 'Feuille de réunion').toString(),
                      style: const TextStyle(
                        color: Colors.brown,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color:
                          Colors.green.withOpacity(0.10),
                      borderRadius:
                          BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.green,
                      ),
                    ),
                    child: Text(
                      (resultat['statut'] ??
                              'Disponible')
                          .toString(),
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Archiver',
                    onPressed: () {
                      archiverFeuille(resultat);
                    },
                    icon: const Icon(
                      Icons.archive,
                      color: Colors.blueGrey,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Supprimer',
                    onPressed: () {
                      supprimerResultat(resultat);
                    },
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 13,
                runSpacing: 13,
                children: [
                  informationBox(
                    titre: 'Date',
                    valeur:
                        '${resultat['date']} - ${resultat['heureCreation']}',
                    icon: Icons.calendar_today,
                    couleur: Colors.blueGrey,
                  ),
                  informationBox(
                    titre: 'Atelier',
                    valeur:
                        resultat['atelier'].toString(),
                    icon: Icons.factory,
                    couleur: Colors.red,
                  ),
                  informationBox(
                    titre: 'Ligne',
                    valeur:
                        resultat['ligne'].toString(),
                    icon: Icons.alt_route,
                    couleur: Colors.indigo,
                  ),
                  informationBox(
                    titre: 'Équipe',
                    valeur:
                        resultat['equipe'].toString(),
                    icon: Icons.groups,
                    couleur: Colors.teal,
                  ),
                  informationBox(
                    titre: 'Objectif',
                    valeur: afficherNombre(
                      resultat['objectif'],
                    ),
                    icon: Icons.flag,
                    couleur: Colors.deepPurple,
                  ),
                  informationBox(
                    titre: 'Production',
                    valeur: afficherNombre(
                      resultat['production'],
                    ),
                    icon: Icons.factory_outlined,
                    couleur: Colors.blue,
                  ),
                  informationBox(
                    titre: 'Quantité',
                    valeur: afficherNombre(
                      resultat['quantite'],
                    ),
                    icon: Icons.inventory_2,
                    couleur: Colors.orange,
                  ),
                  informationBox(
                    titre: 'Qualité',
                    valeur:
                        '${afficherNombre(resultat['qualite'])} %',
                    icon: Icons.verified,
                    couleur: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F7),
                  borderRadius:
                      BorderRadius.circular(13),
                ),
                child: Text(
                  commentaire.trim().isEmpty
                      ? 'Commentaire : aucun commentaire renseigné.'
                      : 'Commentaire : $commentaire',
                  style: const TextStyle(
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  void dispose() {
    objectifController.dispose();
    productionController.dispose();
    quantiteController.dispose();
    qualiteController.dispose();
    commentaireController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maintenant = DateTime.now();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Agent de maîtrise - Résultats de la veille',
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1250,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Préparer la réunion matinale',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 37,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Saisissez les résultats puis créez la feuille envoyée automatiquement au Leader.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 25),

                Container(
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
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations générales',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 17),

                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          SizedBox(
                            width: 270,
                            child:
                                DropdownButtonFormField<
                                    String>(
                              value:
                                  atelierSelectionne,
                              decoration:
                                  const InputDecoration(
                                labelText: 'Atelier',
                                prefixIcon:
                                    Icon(Icons.factory),
                                border:
                                    OutlineInputBorder(),
                              ),
                              items: ateliers.map((atelier) {
                                return DropdownMenuItem(
                                  value: atelier,
                                  child: Text(atelier),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value == null) {
                                  return;
                                }

                                setState(() {
                                  atelierSelectionne =
                                      value;

                                  final lignes =
                                      lignesParAtelier[
                                              value] ??
                                          [];

                                  ligneSelectionnee =
                                      lignes.isEmpty
                                          ? ''
                                          : lignes.first;
                                });
                              },
                            ),
                          ),

                          SizedBox(
                            width: 270,
                            child:
                                DropdownButtonFormField<
                                    String>(
                              value:
                                  lignesDisponibles.contains(
                                ligneSelectionnee,
                              )
                                      ? ligneSelectionnee
                                      : null,
                              decoration:
                                  const InputDecoration(
                                labelText: 'Ligne',
                                prefixIcon:
                                    Icon(Icons.alt_route),
                                border:
                                    OutlineInputBorder(),
                              ),
                              items: lignesDisponibles
                                  .map((ligne) {
                                return DropdownMenuItem(
                                  value: ligne,
                                  child: Text(ligne),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    ligneSelectionnee =
                                        value;
                                  });
                                }
                              },
                            ),
                          ),

                          SizedBox(
                            width: 270,
                            child:
                                DropdownButtonFormField<
                                    String>(
                              value:
                                  equipeSelectionnee,
                              decoration:
                                  const InputDecoration(
                                labelText: 'Équipe',
                                prefixIcon:
                                    Icon(Icons.groups),
                                border:
                                    OutlineInputBorder(),
                              ),
                              items: equipes.map((equipe) {
                                return DropdownMenuItem(
                                  value: equipe,
                                  child: Text(equipe),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    equipeSelectionnee =
                                        value;
                                  });
                                }
                              },
                            ),
                          ),

                          Container(
                            width: 270,
                            height: 57,
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 15,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  const Color(0xFFF7F7F7),
                              borderRadius:
                                  BorderRadius.circular(5),
                              border: Border.all(
                                color: Colors.black38,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  color: Colors.blueGrey,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    formaterDate(maintenant),
                                    style: const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Container(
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
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Résultats de production',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 17),

                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          champNombre(
                            controller:
                                objectifController,
                            titre: 'Objectif prévu',
                            exemple: 'Exemple : 500',
                            icon: Icons.flag,
                            couleur:
                                Colors.deepPurple,
                          ),
                          champNombre(
                            controller:
                                productionController,
                            titre:
                                'Production réalisée',
                            exemple: 'Exemple : 480',
                            icon: Icons.factory,
                            couleur: Colors.blue,
                          ),
                          champNombre(
                            controller:
                                quantiteController,
                            titre:
                                'Quantité conforme',
                            exemple: 'Exemple : 470',
                            icon:
                                Icons.inventory_2,
                            couleur: Colors.orange,
                          ),
                          champNombre(
                            controller:
                                qualiteController,
                            titre: 'Qualité',
                            exemple: 'Exemple : 98,5',
                            icon: Icons.verified,
                            couleur: Colors.green,
                            suffixe: '%',
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      TextField(
                        controller:
                            commentaireController,
                        maxLines: 5,
                        decoration:
                            const InputDecoration(
                          labelText:
                              'Commentaire Agent de maîtrise',
                          hintText:
                              'Exemple : arrêt Robot 2 pendant 15 minutes, défaut qualité, opérateur absent...',
                          alignLabelWithHint: true,
                          prefixIcon:
                              Icon(Icons.comment),
                          border:
                              OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        height: 59,
                        child: ElevatedButton.icon(
                          onPressed:
                              enregistrementEnCours
                                  ? null
                                  : enregistrerResultats,
                          icon: enregistrementEnCours
                              ? const SizedBox(
                                  width: 21,
                                  height: 21,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.description),
                          label: Text(
                            enregistrementEnCours
                                ? 'CRÉATION...'
                                : 'CRÉER LA FEUILLE DE RÉUNION',
                            style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                              fontSize: 16,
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
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                const Text(
                  'Mes feuilles de réunion',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                historiqueSaisies(),

                const SizedBox(height: 35),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
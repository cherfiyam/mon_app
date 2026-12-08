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

  // Les identifiants des widgets ajoutés à la réunion en cours.
  final List<String> pointsAjoutes = [];

  // Le texte saisi pour chaque widget ajouté.
  final Map<String, TextEditingController> pointControllers = {};

  static const List<int> _couleursDisponibles = [
    0xFFF44336,
    0xFFFF9800,
    0xFFFFC107,
    0xFF4CAF50,
    0xFF009688,
    0xFF2196F3,
    0xFF3F51B5,
    0xFF9C27B0,
    0xFF795548,
    0xFF607D8B,
  ];

  static const Map<String, IconData> _iconesDisponibles = {
    'shield': Icons.health_and_safety,
    'quality': Icons.verified,
    'build': Icons.build,
    'factory': Icons.factory,
    'people': Icons.groups,
    'truck': Icons.local_shipping,
    'clean': Icons.cleaning_services,
    'checklist': Icons.fact_check,
    'warning': Icons.warning_amber,
    'idea': Icons.lightbulb,
    'chart': Icons.show_chart,
    'settings': Icons.settings,
    'inventory': Icons.inventory_2,
    'star': Icons.star,
    'more': Icons.more_horiz,
  };

  List<Map<String, dynamic>> get widgetsPersonnalises {
    return AppData.widgetsLeaderParProfil.putIfAbsent(
      'Agent de maîtrise',
      () => <Map<String, dynamic>>[],
    );
  }


  Widget titreSection({
    required String titre,
    required IconData icon,
    required Color couleur,
  }) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: couleur,
          child: Icon(
            icon,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 11),
        Text(
          titre,
          style: TextStyle(
            color: couleur,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color couleurWidget(Map<String, dynamic> element) {
    final valeur = element['couleur'];
    return Color(valeur is int ? valeur : 0xFF607D8B);
  }

  IconData iconeWidget(Map<String, dynamic> element) {
    final cle = element['icone']?.toString() ?? 'more';
    return _iconesDisponibles[cle] ?? Icons.more_horiz;
  }

  Map<String, dynamic>? widgetParId(String id) {
    for (final element in widgetsPersonnalises) {
      if (element['id']?.toString() == id) {
        return element;
      }
    }
    return null;
  }

  void ajouterPoint(Map<String, dynamic> element) {
    final id = element['id'].toString();
    final nom = element['nom']?.toString() ?? 'Widget';

    if (pointsAjoutes.contains(id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Le widget « $nom » est déjà ajouté.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      pointsAjoutes.add(id);
      pointControllers[id] = TextEditingController();
    });
  }

  void retirerPointDeLaReunion(String id) {
    setState(() {
      pointsAjoutes.remove(id);
      pointControllers.remove(id)?.dispose();
    });
  }

  Future<void> ouvrirEditeurWidget({
    Map<String, dynamic>? widgetExistant,
  }) async {
    final nomController = TextEditingController(
      text: widgetExistant?['nom']?.toString() ?? '',
    );

    int couleurSelectionnee =
        widgetExistant?['couleur'] is int
            ? widgetExistant!['couleur'] as int
            : _couleursDisponibles.first;

    String iconeSelectionnee =
        widgetExistant?['icone']?.toString() ?? 'more';

    final resultat = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(
                    widgetExistant == null ? Icons.add_box : Icons.edit,
                    color: Colors.indigo,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widgetExistant == null
                          ? 'Créer un widget'
                          : 'Modifier le widget',
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 520,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nomController,
                        autofocus: true,
                        maxLength: 30,
                        decoration: const InputDecoration(
                          labelText: 'Nom du widget',
                          hintText: 'Exemple : Audit, Nettoyage, Retard...',
                          prefixIcon: Icon(Icons.title),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Choisir une couleur',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _couleursDisponibles.map((valeur) {
                          final selectionnee = valeur == couleurSelectionnee;
                          return InkWell(
                            onTap: () {
                              setDialogState(() {
                                couleurSelectionnee = valeur;
                              });
                            },
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Color(valeur),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selectionnee
                                      ? Colors.black87
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: selectionnee
                                  ? const Icon(Icons.check, color: Colors.white)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Choisir une icône',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _iconesDisponibles.entries.map((entree) {
                          final selectionnee =
                              entree.key == iconeSelectionnee;
                          final couleur = Color(couleurSelectionnee);
                          return InkWell(
                            onTap: () {
                              setDialogState(() {
                                iconeSelectionnee = entree.key;
                              });
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: selectionnee
                                    ? couleur.withOpacity(0.18)
                                    : const Color(0xFFF3F3F3),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selectionnee
                                      ? couleur
                                      : Colors.black12,
                                  width: selectionnee ? 2 : 1,
                                ),
                              ),
                              child: Icon(
                                entree.value,
                                color: selectionnee
                                    ? couleur
                                    : Colors.blueGrey,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Annuler'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    final nom = nomController.text.trim();
                    if (nom.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Veuillez saisir le nom du widget.'),
                        ),
                      );
                      return;
                    }
                    Navigator.pop(dialogContext, {
                      'nom': nom,
                      'couleur': couleurSelectionnee,
                      'icone': iconeSelectionnee,
                    });
                  },
                  icon: const Icon(Icons.save),
                  label: Text(
                    widgetExistant == null ? 'Créer' : 'Enregistrer',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    nomController.dispose();
    if (resultat == null || !mounted) return;

    setState(() {
      if (widgetExistant == null) {
        widgetsPersonnalises.add({
          'id': DateTime.now().microsecondsSinceEpoch.toString(),
          ...resultat,
        });
      } else {
        widgetExistant
          ..['nom'] = resultat['nom']
          ..['couleur'] = resultat['couleur']
          ..['icone'] = resultat['icone'];
      }
    });
  }

  Future<void> supprimerWidget(Map<String, dynamic> element) async {
    final id = element['id'].toString();
    final nom = element['nom']?.toString() ?? 'Widget';

    final confirmer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_forever, color: Colors.red, size: 48),
          title: const Text('Supprimer le widget ?'),
          content: Text(
            'Le widget « $nom » sera supprimé de votre profil. '
            'Cette action est irréversible.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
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

    if (confirmer != true || !mounted) return;

    setState(() {
      widgetsPersonnalises.removeWhere(
        (widget) => widget['id']?.toString() == id,
      );
      pointsAjoutes.remove(id);
      pointControllers.remove(id)?.dispose();
    });
  }

  List<Map<String, dynamic>> construirePointsReunion() {
    final resultat = <Map<String, dynamic>>[];

    for (final id in pointsAjoutes) {
      final element = widgetParId(id);
      if (element == null) continue;

      resultat.add({
        'idWidget': id,
        'titre': element['nom']?.toString() ?? 'Widget',
        'couleur': element['couleur'],
        'icone': element['icone'],
        'information': pointControllers[id]?.text.trim() ?? '',
      });
    }

    return resultat;
  }

  Widget miniBoxWidget(Map<String, dynamic> element) {
    final id = element['id'].toString();
    final nom = element['nom']?.toString() ?? 'Widget';
    final couleur = couleurWidget(element);
    final dejaAjoute = pointsAjoutes.contains(id);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: dejaAjoute
            ? Colors.grey.withOpacity(0.10)
            : couleur.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: dejaAjoute ? Colors.black12 : couleur,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: dejaAjoute ? null : () => ajouterPoint(element),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: dejaAjoute ? Colors.grey : couleur,
                      child: Icon(
                        iconeWidget(element),
                        color: Colors.white,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        nom,
                        style: TextStyle(
                          color: dejaAjoute ? Colors.black38 : couleur,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Icon(
                      dejaAjoute ? Icons.check_circle : Icons.add_circle,
                      color: dejaAjoute ? Colors.grey : couleur,
                    ),
                  ],
                ),
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Gérer ce widget',
            onSelected: (action) {
              if (action == 'modifier') {
                ouvrirEditeurWidget(widgetExistant: element);
              } else if (action == 'supprimer') {
                supprimerWidget(element);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'modifier',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Colors.indigo),
                    SizedBox(width: 10),
                    Text('Modifier'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'supprimer',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Supprimer'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget lignePointAjoute(String id) {
    final element = widgetParId(id);
    if (element == null) return const SizedBox.shrink();

    final nom = element['nom']?.toString() ?? 'Widget';
    final couleur = couleurWidget(element);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: couleur.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: couleur.withOpacity(0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 150,
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
            decoration: BoxDecoration(
              color: couleur.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(iconeWidget(element), color: couleur),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    nom,
                    style: TextStyle(
                      color: couleur,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: pointControllers[id],
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Informations à ajouter',
                hintText: 'Saisir le point à présenter pendant la réunion...',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Retirer de la réunion',
            onPressed: () => retirerPointDeLaReunion(id),
            icon: const Icon(Icons.close, color: Colors.red),
          ),
        ],
      ),
    );
  }

  Widget pointsReunionSection() {
    final listeAjoutee = pointsAjoutes.isEmpty
        ? Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black12),
            ),
            child: const Column(
              children: [
                Icon(Icons.playlist_add, color: Colors.black38, size: 42),
                SizedBox(height: 10),
                Text(
                  'Aucun point ajouté. Créez ou choisissez un widget à droite.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
          )
        : Column(
            children: pointsAjoutes.map(lignePointAjoute).toList(),
          );

    final palette = Container(
      width: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.widgets, color: Colors.indigo),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Mes widgets',
                  style: TextStyle(
                    color: Colors.indigo,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Chaque leader crée ses propres widgets, avec le nom, la couleur et l’icône de son choix.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => ouvrirEditeurWidget(),
            icon: const Icon(Icons.add),
            label: const Text('Nouveau widget'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 14),
          if (widgetsPersonnalises.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: const Text(
                'Aucun widget créé. Cliquez sur « Nouveau widget ».',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
            )
          else
            ...widgetsPersonnalises.map(miniBoxWidget),
        ],
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.indigo.withOpacity(0.40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titreSection(
            titre: 'Points à traiter pendant la réunion',
            icon: Icons.view_list,
            couleur: Colors.indigo,
          ),
          const SizedBox(height: 8),
          const Text(
            'Ajoutez vos widgets personnalisés puis complétez les informations de la réunion.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 850) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    palette,
                    const SizedBox(height: 18),
                    listeAjoutee,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: listeAjoutee),
                  const SizedBox(width: 18),
                  palette,
                ],
              );
            },
          ),
        ],
      ),
    );
  }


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
    for (final controller in pointControllers.values) { controller.dispose(); }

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
                const SizedBox(height: 22),
                pointsReunionSection(),

                const SizedBox(height: 35),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../app_data.dart';

class LeaderReunionMatinalePage extends StatefulWidget {
  final String leaderName;

  const LeaderReunionMatinalePage({
    super.key,
    this.leaderName = 'Leader',
  });

  @override
  State<LeaderReunionMatinalePage> createState() =>
      _LeaderReunionMatinalePageState();
}

class _LeaderReunionMatinalePageState
    extends State<LeaderReunionMatinalePage> {
  final TextEditingController commentaireLeaderController =
      TextEditingController();

  final TextEditingController documentController =
      TextEditingController();

  bool reunionEnregistree = false;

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
      widget.leaderName,
      () => <Map<String, dynamic>>[],
    );
  }

  Map<String, dynamic>? get resultatVeille {
    if (AppData.resultatsVeille.isEmpty) {
      return null;
    }

    return AppData.resultatsVeille.last;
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

  num convertirNombre(dynamic valeur) {
    if (valeur is num) {
      return valeur;
    }

    return num.tryParse(
          valeur.toString().replaceAll(',', '.'),
        ) ??
        0;
  }

  Widget informationReunion({
    required String titre,
    required String valeur,
    required IconData icon,
  }) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.black12,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.blueGrey,
            child: Icon(
              icon,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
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
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 15,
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

  Widget kpiBox({
    required String titre,
    required String valeur,
    required IconData icon,
    required Color couleur,
  }) {
    return Container(
      width: 250,
      height: 130,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: couleur.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: couleur,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 31,
            backgroundColor: couleur,
            child: Icon(
              icon,
              color: Colors.white,
              size: 31,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 7),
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
          ),
        ],
      ),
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

  void ouvrirAjoutDocument() {
    final TextEditingController nomDocumentController =
        TextEditingController(
      text: documentController.text,
    );

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(
                Icons.attach_file,
                color: Colors.indigo,
              ),
              SizedBox(width: 10),
              Text(
                'Ajouter un document',
                style: TextStyle(
                  color: Colors.indigo,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: TextField(
              controller: nomDocumentController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nom du document',
                hintText:
                    'Exemple : rapport_qualite.pdf',
                prefixIcon:
                    Icon(Icons.description),
                border: OutlineInputBorder(),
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
                final nom =
                    nomDocumentController.text.trim();

                if (nom.isEmpty) {
                  return;
                }

                setState(() {
                  documentController.text = nom;
                });

                Navigator.pop(dialogContext);
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    ).whenComplete(
      nomDocumentController.dispose,
    );
  }

  void supprimerDocument() {
    setState(() {
      documentController.clear();
    });
  }

  void enregistrerReunion() {
    final veille = resultatVeille;

    if (veille == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Aucun résultat de la veille disponible. '
            'L’Agent de maîtrise doit d’abord compléter la saisie.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    final commentaireLeader =
        commentaireLeaderController.text.trim();

    if (commentaireLeader.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez saisir le commentaire du Leader.',
          ),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    final maintenant = DateTime.now();

    AppData.compteurReunionMatinale++;

    final reunion = <String, dynamic>{
      'id': AppData.compteurReunionMatinale,
      'date': formaterDate(maintenant),
      'heure': formaterHeure(maintenant),
      'leader': widget.leaderName,
      'atelier': veille['atelier'] ?? '',
      'ligne': veille['ligne'] ?? '',
      'equipe': veille['equipe'] ?? '',
      'objectif':
          convertirNombre(veille['objectif']),
      'production':
          convertirNombre(veille['production']),
      'quantite':
          convertirNombre(veille['quantite']),
      'qualite':
          convertirNombre(veille['qualite']),
      'commentaireAgent':
          veille['commentaireAgent'] ?? '',
      'commentaireLeader': commentaireLeader,
      'pointsReunion': construirePointsReunion(),
      'document':
          documentController.text.trim(),
      'nombreDefautsOuverts':
          AppData.defauts.where((defaut) {
        return defaut['statut'] != 'Clôturé';
      }).length,
      'nombreChecklists':
          AppData.historiqueChecklists.length,
      'statut': 'Validée',
    };

    AppData.reunionsMatinales.add(reunion);

    AppData.managerReports.add({
      'leader': reunion['leader'],
      'zone':
          '${reunion['atelier']} - ${reunion['ligne']}',
      'shift': reunion['equipe'],
      'date': reunion['date'],
      'heure': reunion['heure'],
      'objectif': reunion['objectif'],
      'production': reunion['production'],
      'quantite': reunion['quantite'],
      'qualite': reunion['qualite'],
      'commentaireAgent':
          reunion['commentaireAgent'],
      'commentaireLeader':
          reunion['commentaireLeader'],
      'pointsReunion': reunion['pointsReunion'],
      'document': reunion['document'],
      'nombreDefautsOuverts':
          reunion['nombreDefautsOuverts'],
      'rapport':
          '${reunion['commentaireAgent']}\n'
              '${reunion['commentaireLeader']}',
    });

    setState(() {
      reunionEnregistree = true;
    });

    commentaireLeaderController.clear();
    documentController.clear();

    for (final controller in pointControllers.values) {
      controller.dispose();
    }
    pointControllers.clear();
    pointsAjoutes.clear();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 31,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Réunion validée',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'La réunion matinale '
            'n°${AppData.compteurReunionMatinale} '
            'a été enregistrée.\n\n'
            'Le rapport est maintenant disponible '
            'dans l’espace Manager.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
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

  @override
  void dispose() {
    commentaireLeaderController.dispose();
    documentController.dispose();

    for (final controller in pointControllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final veille = resultatVeille;
    final maintenant = DateTime.now();

    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Leader - Réunion matinale',
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 1250,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Réunion matinale',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Présentation des résultats de la veille '
                  'et préparation des priorités de la journée.',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.black12,
                    ),
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      informationReunion(
                        titre: 'Date',
                        valeur:
                            formaterDate(maintenant),
                        icon:
                            Icons.calendar_today,
                      ),
                      informationReunion(
                        titre: 'Leader',
                        valeur: widget.leaderName,
                        icon: Icons.person,
                      ),
                      informationReunion(
                        titre: 'Atelier',
                        valeur: veille == null
                            ? 'Non renseigné'
                            : (veille['atelier'] ?? '')
                                .toString(),
                        icon: Icons.factory,
                      ),
                      informationReunion(
                        titre: 'Ligne',
                        valeur: veille == null
                            ? 'Non renseignée'
                            : (veille['ligne'] ?? '')
                                .toString(),
                        icon: Icons.alt_route,
                      ),
                      informationReunion(
                        titre: 'Équipe',
                        valeur: veille == null
                            ? 'Non renseignée'
                            : (veille['equipe'] ?? '')
                                .toString(),
                        icon: Icons.groups,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                if (veille == null)
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color:
                          Colors.orange.withOpacity(0.08),
                      borderRadius:
                          BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.orange,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.orange,
                          size: 38,
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Aucun résultat de la veille disponible.\n'
                            'L’Agent de maîtrise doit d’abord '
                            'saisir les résultats.',
                            style: TextStyle(
                              fontSize: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: [
                      kpiBox(
                        titre: 'Objectif',
                        valeur:
                            '${veille['objectif']}',
                        icon: Icons.flag,
                        couleur: Colors.indigo,
                      ),
                      kpiBox(
                        titre: 'Production',
                        valeur:
                            '${veille['production']}',
                        icon: Icons.factory,
                        couleur: Colors.blue,
                      ),
                      kpiBox(
                        titre: 'Quantité',
                        valeur:
                            '${veille['quantite']}',
                        icon: Icons.inventory_2,
                        couleur: Colors.orange,
                      ),
                      kpiBox(
                        titre: 'Qualité',
                        valeur:
                            '${veille['qualite']} %',
                        icon: Icons.verified,
                        couleur: Colors.green,
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(22),
                      border: Border.all(
                        color:
                            Colors.blueGrey.withOpacity(
                          0.35,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        titreSection(
                          titre:
                              'Commentaire Agent de maîtrise',
                          icon:
                              Icons.manage_accounts,
                          couleur: Colors.blueGrey,
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          constraints:
                              const BoxConstraints(
                            minHeight: 110,
                          ),
                          padding:
                              const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFFF7F7F7),
                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),
                          ),
                          child: Text(
                            (veille['commentaireAgent'] ??
                                        '')
                                    .toString()
                                    .trim()
                                    .isEmpty
                                ? 'Aucun commentaire renseigné.'
                                : veille[
                                        'commentaireAgent']
                                    .toString(),
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(22),
                      border: Border.all(
                        color:
                            Colors.indigo.withOpacity(
                          0.40,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        titreSection(
                          titre: 'Commentaire Leader',
                          icon: Icons.comment,
                          couleur: Colors.indigo,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller:
                              commentaireLeaderController,
                          maxLines: 6,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Votre commentaire',
                            hintText:
                                'Priorités, actions, consignes, '
                                'problèmes à surveiller...',
                            alignLabelWithHint: true,
                            prefixIcon:
                                Icon(Icons.edit_note),
                            border:
                                OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  pointsReunionSection(),

                  const SizedBox(height: 22),

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(22),
                      border: Border.all(
                        color:
                            Colors.orange.withOpacity(
                          0.45,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        titreSection(
                          titre: 'Document joint',
                          icon: Icons.attach_file,
                          couleur: Colors.orange,
                        ),
                        const SizedBox(height: 16),

                        if (documentController
                            .text.isEmpty)
                          OutlinedButton.icon(
                            onPressed:
                                ouvrirAjoutDocument,
                            icon: const Icon(
                              Icons.upload_file,
                            ),
                            label: const Text(
                              'AJOUTER UN DOCUMENT',
                            ),
                            style:
                                OutlinedButton.styleFrom(
                              foregroundColor:
                                  Colors.orange,
                              side: const BorderSide(
                                color: Colors.orange,
                              ),
                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 17,
                              ),
                            ),
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding:
                                const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.orange
                                  .withOpacity(0.08),
                              borderRadius:
                                  BorderRadius.circular(
                                14,
                              ),
                              border: Border.all(
                                color: Colors.orange,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.description,
                                  color: Colors.orange,
                                  size: 30,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    documentController
                                        .text,
                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip:
                                      'Supprimer le document',
                                  onPressed:
                                      supprimerDocument,
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 62,
                    child: ElevatedButton.icon(
                      onPressed:
                          enregistrerReunion,
                      icon: const Icon(
                        Icons.check_circle,
                        size: 27,
                      ),
                      label: const Text(
                        'VALIDER ET ENVOYER AU MANAGER',
                        style: TextStyle(
                          fontSize: 17,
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
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            15,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                if (reunionEnregistree) ...[
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color:
                          Colors.green.withOpacity(0.08),
                      borderRadius:
                          BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.green,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'La réunion a été envoyée au Manager.',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 35),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
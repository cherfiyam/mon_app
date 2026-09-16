import 'package:flutter/material.dart';
import '../app_data.dart';

class OperateurPeintureChecklistPostePage extends StatefulWidget {
  final String employeeName;
  final String poste;
  final String conditionMachine;

  const OperateurPeintureChecklistPostePage({
    super.key,
    required this.employeeName,
    required this.poste,
    required this.conditionMachine,
  });

  @override
  State<OperateurPeintureChecklistPostePage> createState() =>
      _OperateurPeintureChecklistPostePageState();
}

class _OperateurPeintureChecklistPostePageState
    extends State<OperateurPeintureChecklistPostePage> {
  final Map<String, bool?> itemStatus = {};
  final Map<String, String> valeurs = {};
  final Map<String, String> commentaires = {};
  final Map<String, bool> photos = {};

  String problemeRecent = 'Aucun problème';
  final List<String> problemesRecents = [
    'Aucun problème',
    'Pression non conforme',
    'EPI manquant',
    'Machine non conforme',
    'Matière non conforme',
    'Quantité insuffisante',
    'Fuite détectée',
    'Robot peinture non opérationnel',
    'Arrêt urgence non conforme',
    'Autre',
  ];

  List<Map<String, dynamic>> get checklistsFixes {
    return [
      {
        'titre': 'Sécurité',
        'icon': Icons.security,
        'color': Colors.green,
        'items': [
          {
            'nom': 'Port des EPI',
            'photo': 'assets/epi.png',
            'methode': 'Contrôle visuel',
            'reference': 'STD-EPI-001',
            'condition': 'Tous les EPI obligatoires doivent être portés',
            'commentaire': 'Vérifier les EPI avant le démarrage du poste.',
            'icon': Icons.health_and_safety,
          },
          {
            'nom': 'Lunettes de protection',
            'photo': 'assets/lunettes.png',
            'methode': 'Contrôle visuel',
            'reference': 'STD-EPI-002',
            'condition': 'Présence et bon état obligatoires',
            'commentaire': 'Les lunettes ne doivent pas être cassées.',
            'icon': Icons.visibility,
          },
          {
            'nom': 'Gants de protection',
            'photo': 'assets/gants.png',
            'methode': 'Contrôle visuel',
            'reference': 'STD-EPI-003',
            'condition': 'Gants présents, propres et sans déchirure',
            'commentaire': 'Remplacer les gants détériorés.',
            'icon': Icons.pan_tool_alt,
          },
          {
            'nom': 'Chaussures de sécurité',
            'photo': 'assets/chaussures.png',
            'methode': 'Contrôle visuel',
            'reference': 'STD-EPI-004',
            'condition': 'Chaussures de sécurité obligatoires',
            'commentaire': '',
            'icon': Icons.hiking,
          },
        ],
      },
      {
        'titre': 'Machine',
        'icon': Icons.precision_manufacturing,
        'color': Colors.blue,
        'items': [
          {
            'nom': widget.poste,
            'photo': 'assets/${widget.poste}.png',
            'methode': 'Lecture de la valeur sur le manomètre',
            'reference': 'STD-MAC-001',
            'condition': widget.conditionMachine,
            'commentaire': 'Comparer la valeur mesurée à la bonne condition.',
            'icon': Icons.speed,
          },
          {
            'nom': 'Arrêt d’urgence',
            'photo': 'assets/arret_urgence.png',
            'methode': 'Test manuel',
            'reference': 'STD-MAC-002',
            'condition': 'L’arrêt d’urgence doit être fonctionnel',
            'commentaire': 'Tester avant le démarrage de la production.',
            'icon': Icons.emergency,
          },
          {
            'nom': 'Absence de fuite',
            'photo': 'assets/fuite.png',
            'methode': 'Contrôle visuel et auditif',
            'reference': 'STD-MAC-003',
            'condition': 'Aucune fuite d’air, d’huile ou de produit',
            'commentaire': 'Signaler immédiatement toute fuite.',
            'icon': Icons.water_drop,
          },
          {
            'nom': 'Robot peinture',
            'photo': 'assets/robot_peinture.png',
            'methode': 'Contrôle visuel et test de fonctionnement',
            'reference': 'STD-MAC-004',
            'condition': 'Robot opérationnel et sans message d’erreur',
            'commentaire': '',
            'icon': Icons.smart_toy,
          },
        ],
      },
      {
        'titre': 'Matière',
        'icon': Icons.inventory_2,
        'color': Colors.orange,
        'items': [
          {
            'nom': 'Référence matière',
            'photo': 'assets/matiere.png',
            'methode': 'Lecture de l’étiquette',
            'reference': 'STD-MAT-001',
            'condition': 'La référence doit correspondre à l’ordre de production',
            'commentaire': '',
            'icon': Icons.qr_code,
          },
          {
            'nom': 'Quantité disponible',
            'photo': 'assets/stock.png',
            'methode': 'Comptage ou consultation du stock',
            'reference': 'STD-MAT-002',
            'condition': 'Quantité suffisante pour la production prévue',
            'commentaire': '',
            'icon': Icons.inventory,
          },
        ],
      },
    ];
  }

  int get totalItems {
    int total = 0;
    for (final checklist in checklistsFixes) {
      total += (checklist['items'] as List).length;
    }
    return total;
  }

  int get checkedItems => itemStatus.values.where((value) => value != null).length;

  bool get hasAnomalie => itemStatus.values.any((value) => value == false);

  Widget kpiBox(String title, String value, IconData icon, Color color) {
    return Container(
      width: 220,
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
          Expanded(
            child: Column(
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
          ),
        ],
      ),
    );
  }

  Widget checklistCard(Map<String, dynamic> checklist) {
    final String titre = checklist['titre'].toString();
    final IconData icon = checklist['icon'] as IconData;
    final Color color = checklist['color'] as Color;
    final List items = checklist['items'] as List;

    return Container(
      width: 560,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Text(
                titre,
                style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...items.map(
            (item) => conditionItem(
              titre,
              Map<String, dynamic>.from(item as Map),
              color,
            ),
          ),
        ],
      ),
    );
  }

  Widget conditionItem(
    String section,
    Map<String, dynamic> item,
    Color color,
  ) {
    final String nom =
        (item['nom'] ?? item['label'] ?? 'Contrôle').toString();
    final String key = '$section-$nom';
    final bool? ok = itemStatus[key];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: ok == true
            ? Colors.green.withOpacity(0.07)
            : ok == false
                ? Colors.red.withOpacity(0.06)
                : const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: ok == true
              ? Colors.green
              : ok == false
                  ? Colors.red
                  : Colors.black12,
          width: 1.6,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  item['icon'] as IconData? ?? Icons.check_circle_outline,
                  color: color,
                  size: 30,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nom,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      section,
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Voir les informations',
                onPressed: () {
                  afficherInformationsControle(
                    section: section,
                    item: item,
                    color: color,
                  );
                },
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.blueGrey,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      itemStatus[key] = true;
                      commentaires[key] = '';
                      photos[key] = false;
                    });
                  },
                  icon: const Icon(Icons.check_circle, size: 20),
                  label: const Text(
                    'OK',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        ok == true ? Colors.green : Colors.grey.shade400,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      itemStatus[key] = false;
                    });
                  },
                  icon: const Icon(Icons.cancel, size: 20),
                  label: const Text(
                    'NON OK',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        ok == false ? Colors.red : Colors.grey.shade400,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              if (ok == true)
                _etatBadge(
                  texte: 'Contrôle conforme',
                  icon: Icons.verified,
                  color: Colors.green,
                ),
              if (ok == false)
                _etatBadge(
                  texte: 'Anomalie détectée',
                  icon: Icons.warning_amber_rounded,
                  color: Colors.red,
                ),
            ],
          ),
          if (section == 'Machine') ...[
            const SizedBox(height: 14),
            TextField(
              onChanged: (value) => valeurs[key] = value,
              decoration: InputDecoration(
                labelText: 'Valeur mesurée / observation',
                hintText: 'Exemple : 5,8 bars',
                prefixIcon: const Icon(Icons.speed),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ],
          if (ok == false) ...[
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.withOpacity(0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.report_problem, color: Colors.red),
                      SizedBox(width: 8),
                      Text(
                        'Informations sur l’anomalie',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    maxLines: 3,
                    onChanged: (value) => commentaires[key] = value,
                    decoration: InputDecoration(
                      labelText: 'Décrire l’anomalie',
                      hintText:
                          'Exemple : pression supérieure à la valeur autorisée',
                      prefixIcon:
                          const Icon(Icons.edit_note, color: Colors.red),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 13),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        photos[key] = true;
                      });
                    },
                    icon: Icon(
                      photos[key] == true
                          ? Icons.check_circle
                          : Icons.camera_alt,
                      color: photos[key] == true
                          ? Colors.green
                          : Colors.orange,
                    ),
                    label: Text(
                      photos[key] == true
                          ? 'Photo anomalie ajoutée'
                          : 'Ajouter une photo',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: photos[key] == true
                          ? Colors.green
                          : Colors.orange,
                      side: BorderSide(
                        color: photos[key] == true
                            ? Colors.green
                            : Colors.orange,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _etatBadge({
    required String texte,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 7),
          Text(
            texte,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void afficherInformationsControle({
    required String section,
    required Map<String, dynamic> item,
    required Color color,
  }) {
    final String nom =
        (item['nom'] ?? item['label'] ?? 'Contrôle').toString();
    final String photo = (item['photo'] ?? '').toString();
    final String methode =
        (item['methode'] ?? 'Non renseignée').toString();
    final String reference =
        (item['reference'] ?? 'Non renseignée').toString();
    final String condition =
        (item['condition'] ?? 'Non renseignée').toString();
    final String commentaire = (item['commentaire'] ?? '').toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          titlePadding: EdgeInsets.zero,
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
          title: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            color: color.withOpacity(0.10),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: color,
                  child: Icon(
                    item['icon'] as IconData? ?? Icons.info_outline,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nom,
                        style: TextStyle(
                          color: color,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        section,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          content: SizedBox(
            width: 650,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  infoTechniqueBox(
                    icon: Icons.image,
                    titre: 'Photo de référence',
                    contenu:
                        photo.isEmpty ? 'Aucune photo renseignée' : photo,
                    color: Colors.blueGrey,
                  ),
                  const SizedBox(height: 12),
                  infoTechniqueBox(
                    icon: Icons.fact_check,
                    titre: 'Méthode de contrôle',
                    contenu: methode,
                    color: Colors.indigo,
                  ),
                  const SizedBox(height: 12),
                  infoTechniqueBox(
                    icon: Icons.description,
                    titre: 'Référence standard',
                    contenu: reference,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  infoTechniqueBox(
                    icon: Icons.verified,
                    titre: 'Bonne condition',
                    contenu: condition,
                    color: Colors.green,
                  ),
                  if (commentaire.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    infoTechniqueBox(
                      icon: Icons.comment,
                      titre: 'Commentaire',
                      contenu: commentaire,
                      color: Colors.purple,
                    ),
                  ],
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.orange.withOpacity(0.40),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Comparer l’état réel avec la bonne condition. '
                            'Si elle n’est pas respectée, choisir NON OK et décrire l’anomalie.',
                            style: TextStyle(
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.pop(dialogContext),
              icon: const Icon(Icons.close),
              label: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  Widget infoTechniqueBox({
    required IconData icon,
    required String titre,
    required String contenu,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  contenu,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 15,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic>? trouverControleAvecCle(String cle) {
    for (final section in checklistsFixes) {
      final String titreSection = (section['titre'] ?? '').toString();
      final List items = section['items'] as List? ?? [];

      for (final itemBrut in items) {
        final item = Map<String, dynamic>.from(itemBrut as Map);
        final String nom =
            (item['nom'] ?? item['label'] ?? 'Contrôle').toString();
        final String cleControle = '$titreSection-$nom';

        if (cleControle == cle) {
          return {
            ...item,
            'section': titreSection,
          };
        }
      }
    }
    return null;
  }

  void enregistrer() {
    if (checkedItems < totalItems) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez répondre OK ou NON OK pour tous les contrôles.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final anomalies = itemStatus.entries
        .where((element) => element.value == false)
        .toList();

    final anomalieSansDescription = anomalies.any((element) {
      return (commentaires[element.key] ?? '').trim().isEmpty;
    });

    if (anomalieSansDescription) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez décrire chaque anomalie avant l’enregistrement.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final maintenant = DateTime.now();
    final date =
        '${maintenant.day.toString().padLeft(2, '0')}/'
        '${maintenant.month.toString().padLeft(2, '0')}/'
        '${maintenant.year}';
    final heure =
        '${maintenant.hour.toString().padLeft(2, '0')}:'
        '${maintenant.minute.toString().padLeft(2, '0')}';

    AppData.compteurChecklist++;

    final List<Map<String, dynamic>> detailsControles = [];

    for (final entry in itemStatus.entries) {
      final controle = trouverControleAvecCle(entry.key);

      detailsControles.add({
        'controle': entry.key,
        'section': controle?['section'] ?? '',
        'nom': controle?['nom'] ?? controle?['label'] ?? entry.key,
        'conforme': entry.value == true,
        'valeur': valeurs[entry.key] ?? '',
        'bonneCondition': controle?['condition'] ?? '',
        'methode': controle?['methode'] ?? '',
        'reference': controle?['reference'] ?? '',
        'photoReference': controle?['photo'] ?? '',
        'commentaire': commentaires[entry.key] ?? '',
        'photoAnomalie':
            photos[entry.key] == true ? 'photo_anomalie.png' : '',
      });
    }

    final bool avecAnomalie = anomalies.isNotEmpty;

    AppData.historiqueChecklists.add({
      'id': AppData.compteurChecklist,
      'date': date,
      'heure': heure,
      'operateur': widget.employeeName,
      'atelier': 'Peinture',
      'ligne': 'Ligne C',
      'poste': widget.poste,
      'checklist': 'Checklist ${widget.poste}',
      'statut': avecAnomalie ? 'Avec anomalie' : 'Terminée',
      'couleur': avecAnomalie ? 'Rouge' : 'Vert',
      'nombreAnomalies': anomalies.length,
      'details': detailsControles,
    });

    for (final anomalie in anomalies) {
      final controle = trouverControleAvecCle(anomalie.key);
      AppData.compteurDefaut++;

      AppData.defauts.add({
        'id': AppData.compteurDefaut,
        'checklistId': AppData.compteurChecklist,
        'date': date,
        'heure': heure,
        'operateur': widget.employeeName,
        'atelier': 'Peinture',
        'ligne': 'Ligne C',
        'poste': widget.poste,
        'checklist': 'Checklist ${widget.poste}',
        'section': controle?['section'] ?? '',
        'controle':
            controle?['nom'] ?? controle?['label'] ?? anomalie.key,
        'valeurMesuree': valeurs[anomalie.key] ?? '',
        'bonneCondition': controle?['condition'] ?? '',
        'methode': controle?['methode'] ?? '',
        'reference': controle?['reference'] ?? '',
        'description': commentaires[anomalie.key] ?? '',
        'photoReference': controle?['photo'] ?? '',
        'photo':
            photos[anomalie.key] == true ? 'photo_anomalie.png' : '',
        'priorite': 'Urgente',
        'statut': 'Ouvert',
        'responsable': 'Leader et Agent de maîtrise',
        'decision': '',
        'actionCorrective': '',
        'dateCloture': '',
        'heureCloture': '',
        'corrigePar': '',
      });

      AppData.anomaliesProduction.add({
        'date': date,
        'heure': heure,
        'ligne': 'Ligne C',
        'modele': widget.poste,
        'poste': widget.poste,
        'probleme':
            controle?['nom'] ?? controle?['label'] ?? anomalie.key,
        'commentaire': commentaires[anomalie.key] ?? '',
        'action': 'Décision Leader / Agent de maîtrise',
        'priorite': 'Urgent',
        'statut': 'Ouvert',
        'declarePar': widget.employeeName,
        'service': 'Leader et Agent de maîtrise',
        'photo':
            photos[anomalie.key] == true ? 'photo_anomalie.png' : '',
      });
    }

    AppData.checklistDone[widget.employeeName] = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                avecAnomalie
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle,
                color: avecAnomalie ? Colors.red : Colors.green,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  avecAnomalie
                      ? 'Checklist enregistrée en rouge'
                      : 'Checklist enregistrée en vert',
                  style: TextStyle(
                    color: avecAnomalie ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            avecAnomalie
                ? '${anomalies.length} anomalie(s) détectée(s).\n\n'
                    'Un défaut a été créé automatiquement.\n\n'
                    'Une alerte est disponible pour le Leader et l’Agent de maîtrise.\n\n'
                    'Checklist n°${AppData.compteurChecklist}.'
                : 'Tous les contrôles sont OK.\n\n'
                    'La checklist est enregistrée dans l’historique.\n\n'
                    'Checklist n°${AppData.compteurChecklist}.',
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);

                if (!mounted) return;

                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.check),
              label: const Text('OK'),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    avecAnomalie ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final int anomalies =
        itemStatus.values.where((value) => value == false).length;
    final int progression = totalItems == 0
        ? 0
        : ((checkedItems / totalItems) * 100).round();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text('Checklist peinture - ${widget.poste}'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1250),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.poste,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Opérateur : ${widget.employeeName}',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 26),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    kpiBox(
                      'Contrôles',
                      '$checkedItems / $totalItems',
                      Icons.fact_check,
                      Colors.blue,
                    ),
                    kpiBox(
                      'Progression',
                      '$progression %',
                      Icons.percent,
                      Colors.indigo,
                    ),
                    kpiBox(
                      'Anomalies',
                      anomalies.toString(),
                      Icons.warning_amber_rounded,
                      anomalies > 0 ? Colors.red : Colors.green,
                    ),
                    kpiBox(
                      'État',
                      checkedItems < totalItems
                          ? 'En cours'
                          : hasAnomalie
                              ? 'Rouge'
                              : 'Vert',
                      checkedItems < totalItems
                          ? Icons.hourglass_top
                          : hasAnomalie
                              ? Icons.cancel
                              : Icons.check_circle,
                      checkedItems < totalItems
                          ? Colors.orange
                          : hasAnomalie
                              ? Colors.red
                              : Colors.green,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: totalItems == 0 ? 0 : checkedItems / totalItems,
                    minHeight: 12,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      hasAnomalie
                          ? Colors.red
                          : checkedItems == totalItems
                              ? Colors.green
                              : Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: checklistsFixes
                      .map((checklist) => checklistCard(checklist))
                      .toList(),
                ),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: problemeRecent,
                    decoration: const InputDecoration(
                      labelText: 'Problème général rencontré',
                      prefixIcon: Icon(Icons.report_problem),
                      border: OutlineInputBorder(),
                    ),
                    items: problemesRecents.map((probleme) {
                      return DropdownMenuItem<String>(
                        value: probleme,
                        child: Text(probleme),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        problemeRecent = value;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton.icon(
                    onPressed: enregistrer,
                    icon: Icon(
                      hasAnomalie
                          ? Icons.warning_amber_rounded
                          : Icons.save,
                    ),
                    label: Text(
                      hasAnomalie
                          ? 'ENREGISTRER ET ENVOYER LES ALERTES'
                          : 'ENREGISTRER LA CHECKLIST',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          hasAnomalie ? Colors.red : Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 35),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

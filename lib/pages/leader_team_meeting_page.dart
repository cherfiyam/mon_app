import 'package:flutter/material.dart';
import '../app_data.dart';

class LeaderTeamMeetingPage extends StatefulWidget {
  const LeaderTeamMeetingPage({super.key});

  @override
  State<LeaderTeamMeetingPage> createState() => _LeaderTeamMeetingPageState();
}

class _LeaderTeamMeetingPageState extends State<LeaderTeamMeetingPage> {
  final objectifController = TextEditingController(text: '90');
  final volumeController = TextEditingController(text: '65');
  final qualiteController = TextEditingController(text: '95');
  final rapportController = TextEditingController();

  final List<String> postes = [
    'Tous les postes',
    'Poste Assemblage',
    'Poste Qualité',
    'Poste Maintenance',
    'Poste Logistique',
    'Poste injection des poste '
    'Poste peinture'
  ];

  final List<String> equipes = [
    'Équipe A',
    'Équipe B',
    'Équipe C',
    'Équipe E'
    'Équipe F'
  ];

  final List<String> periodes = [
    'Matin',
    'Soir',
  ];

  String posteSelected = 'Tous les postes';
  String equipeSelected = 'Équipe A';
  String periodeSelected = 'Matin';

  final List<String> remplacants = [
    'Jean Dupont',
    'Sophie Martin',
    'Lucas Bernard',
    'Emma Robert',
    'Yamina Cherfi',
  ];

  final List<Map<String, dynamic>> presenceEquipe = [
    {
      'nom': 'Y.C',
      'statut': 'Présent',
      'remplacant': null,
      'color': Colors.green,
    },
    {
      'nom': 'A.B',
      'statut': 'Présent',
      'remplacant': null,
      'color': Colors.green,
    },
    {
      'nom': 'S.M',
      'statut': 'Absent',
      'remplacant': null,
      'color': Colors.orange,
    },
    {
      'nom': 'M.K',
      'statut': 'Absent',
      'remplacant': null,
      'color': Colors.red,
    },
  ];

  final List<Map<String, dynamic>> widgetsActifs = [
    {'id': 'presence', 'titre': 'Présence équipe', 'taille': 'L'},
    {'id': 'objectif', 'titre': 'Objectif / Résultat veille', 'taille': 'L'},
    {'id': 'anomalies', 'titre': 'Top anomalies', 'taille': 'L'},
    {'id': 'maintenance', 'titre': 'Suivi maintenance', 'taille': 'M'},
    {'id': 'rapport', 'titre': 'Rapport du jour', 'taille': 'M'},
    {'id': 'mood', 'titre': 'Mood équipe', 'taille': 'M'},
    {'id': 'actions', 'titre': 'Plan d’actions', 'taille': 'M'},
    {'id': 'checklist', 'titre': 'Checklists validées', 'taille': 'M'},
    {'id': 'audits', 'titre': 'Audits du jour', 'taille': 'M'},
  ];

  final List<Map<String, dynamic>> bibliotheque = [
    {'id': 'presence', 'titre': 'Présence équipe'},
    {'id': 'objectif', 'titre': 'Objectif / Résultat veille'},
    {'id': 'anomalies', 'titre': 'Top anomalies'},
    {'id': 'maintenance', 'titre': 'Suivi maintenance'},
    {'id': 'rapport', 'titre': 'Rapport du jour'},
    {'id': 'mood', 'titre': 'Mood équipe'},
    {'id': 'actions', 'titre': 'Plan d’actions'},
    {'id': 'checklist', 'titre': 'Checklists validées'},
    {'id': 'audits', 'titre': 'Audits du jour'},
  ];

  double largeurWidget(String taille) {
    if (taille == 'S') return 360;
    if (taille == 'L') return 760;
    return 520;
  }

  double hauteurWidget(String taille) {
    if (taille == 'S') return 260;
    if (taille == 'L') return 430;
    return 340;
  }

  IconData iconWidget(String id) {
    switch (id) {
      case 'presence':
        return Icons.groups;
      case 'objectif':
        return Icons.flag;
      case 'anomalies':
        return Icons.warning_amber_rounded;
      case 'maintenance':
        return Icons.build;
      case 'rapport':
        return Icons.description;
      case 'mood':
        return Icons.mood;
      case 'actions':
        return Icons.task_alt;
      case 'checklist':
        return Icons.fact_check;
      case 'audits':
        return Icons.assignment_turned_in;
      default:
        return Icons.widgets;
    }
  }

  Color colorWidget(String id) {
    switch (id) {
      case 'presence':
        return Colors.green;
      case 'objectif':
        return Colors.red;
      case 'anomalies':
        return Colors.orange;
      case 'maintenance':
        return Colors.blueGrey;
      case 'rapport':
        return Colors.purple;
      case 'mood':
        return Colors.pink;
      case 'actions':
        return Colors.indigo;
      case 'checklist':
        return Colors.teal;
      case 'audits':
        return Colors.deepOrange;
      default:
        return Colors.red;
    }
  }

  String descriptionWidget(String id) {
    switch (id) {
      case 'presence':
        return 'Afficher les présents, absents et choisir les remplaçants.';
      case 'objectif':
        return 'Saisir l’objectif, le volume réalisé et la qualité.';
      case 'anomalies':
        return 'Voir les anomalies principales de la journée.';
      case 'maintenance':
        return 'Suivre les actions maintenance en cours.';
      case 'rapport':
        return 'Rédiger et envoyer le rapport du jour au manager.';
      case 'mood':
        return 'Voir l’humeur globale de l’équipe.';
      case 'actions':
        return 'Suivre les actions décidées pendant la réunion.';
      case 'checklist':
        return 'Voir les checklists validées et en attente.';
      case 'audits':
        return 'Voir les audits du jour.';
      default:
        return 'Widget réunion matinale.';
    }
  }

  Widget filtreDropdown({
    required String label,
    required String value,
    required IconData icon,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      width: 230,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Row(
                    children: [
                      Icon(icon, size: 18, color: Colors.blueGrey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget filtresTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          filtreDropdown(
            label: 'POSTE DE TRAVAIL',
            value: posteSelected,
            icon: Icons.work_outline,
            items: postes,
            onChanged: (v) => setState(() => posteSelected = v!),
          ),
          filtreDropdown(
            label: 'ÉQUIPE',
            value: equipeSelected,
            icon: Icons.groups,
            items: equipes,
            onChanged: (v) => setState(() => equipeSelected = v!),
          ),
          filtreDropdown(
            label: 'PÉRIODE',
            value: periodeSelected,
            icon: Icons.calendar_month,
            items: periodes,
            onChanged: (v) => setState(() => periodeSelected = v!),
          ),
        ],
      ),
    );
  }

  void ajouterWidget(Map<String, dynamic> widget) {
    setState(() {
      widgetsActifs.add({
        'id': widget['id'],
        'titre': widget['titre'],
        'taille': 'M',
      });
    });
    Navigator.pop(context);
  }

  void supprimerWidget(int index) {
    setState(() {
      widgetsActifs.removeAt(index);
    });
  }

  void dupliquerWidget(int index) {
    setState(() {
      final copie = Map<String, dynamic>.from(widgetsActifs[index]);
      widgetsActifs.insert(index + 1, copie);
    });
  }

  void modifierTaille(int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Modifier la taille',
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.crop_square),
              title: const Text('Petite'),
              onTap: () {
                setState(() => widgetsActifs[index]['taille'] = 'S');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Moyenne'),
              onTap: () {
                setState(() => widgetsActifs[index]['taille'] = 'M');
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.open_in_full),
              title: const Text('Grande'),
              onTap: () {
                setState(() => widgetsActifs[index]['taille'] = 'L');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void ouvrirAjoutWidget() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ajouter un widget',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choisissez le widget à ajouter dans la réunion matinale.',
                style: TextStyle(color: Colors.black54, fontSize: 16),
              ),
              const SizedBox(height: 22),
              Expanded(
                child: ListView(
                  children: bibliotheque.map((w) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 26,
                          backgroundColor: colorWidget(w['id']),
                          child: Icon(iconWidget(w['id']), color: Colors.white),
                        ),
                        title: Text(
                          w['titre'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          descriptionWidget(w['id']),
                          style: const TextStyle(color: Colors.black54),
                        ),
                        trailing: ElevatedButton.icon(
                          onPressed: () => ajouterWidget(w),
                          icon: const Icon(Icons.add),
                          label: const Text('Ajouter'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void deplacerWidget(int oldIndex, int newIndex) {
    setState(() {
      final item = widgetsActifs.removeAt(oldIndex);
      widgetsActifs.insert(newIndex, item);
    });
  }

  Widget topBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.black12)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: Colors.red,
              child: Icon(Icons.play_circle_fill, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 14),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Préparer réunion',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Préparer la réunion quotidienne',
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(width: 35),
            ElevatedButton.icon(
              onPressed: ouvrirAjoutWidget,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un widget'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Disposition sauvegardée'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              icon: const Icon(Icons.save),
              label: const Text('Sauvegarder'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget meetingWidgetCard(
    Map<String, dynamic> data,
    int index,
    double maxWidth,
  ) {
    final bool isSmall = maxWidth < 800;
    final width = isSmall ? maxWidth : largeurWidget(data['taille']);
    final height = hauteurWidget(data['taille']);

    return DragTarget<int>(
      onAcceptWithDetails: (details) {
        deplacerWidget(details.data, index);
      },
      builder: (context, candidateData, rejectedData) {
        return LongPressDraggable<int>(
          data: index,
          feedback: Material(
            color: Colors.transparent,
            child: Opacity(
              opacity: 0.85,
              child: SizedBox(
                width: width,
                height: height,
                child: widgetContainer(data, index),
              ),
            ),
          ),
          child: SizedBox(
            width: width,
            height: height,
            child: widgetContainer(data, index),
          ),
        );
      },
    );
  }

  Widget widgetContainer(Map<String, dynamic> data, int index) {
    final id = data['id'];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.drag_indicator, color: Colors.grey),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 20,
                backgroundColor: colorWidget(id),
                child: Icon(iconWidget(id), color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  data['titre'],
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Modifier taille',
                onPressed: () => modifierTaille(index),
                icon: const Icon(Icons.settings, color: Colors.orange),
              ),
              IconButton(
                tooltip: 'Dupliquer',
                onPressed: () => dupliquerWidget(index),
                icon: const Icon(Icons.copy, color: Colors.blue),
              ),
              IconButton(
                tooltip: 'Supprimer',
                onPressed: () => supprimerWidget(index),
                icon: const Icon(Icons.close, color: Colors.red),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: contenuWidget(id),
            ),
          ),
        ],
      ),
    );
  }

  Widget contenuWidget(String id) {
    switch (id) {
      case 'presence':
        return presenceContent();
      case 'objectif':
        return objectifContent();
      case 'anomalies':
        return anomaliesContent();
      case 'maintenance':
        return maintenanceContent();
      case 'rapport':
        return rapportContent();
      case 'mood':
        return moodContent();
      case 'actions':
        return actionsContent();
      case 'checklist':
        return checklistContent();
      case 'audits':
        return auditsContent();
      default:
        return const Text('Widget inconnu');
    }
  }

  Widget presenceContent() {
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: presenceEquipe.map((p) {
        final bool present = p['statut'] == 'Présent';
        final Color color = p['color'];

        return Container(
          width: 285,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7F7),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withOpacity(0.6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: present ? Colors.green : color,
                    child: const Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p['nom'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        p['statut'],
                        style: TextStyle(
                          color: present ? Colors.green : color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (present)
                const Text(
                  'Présence validée',
                  style: TextStyle(color: Colors.black54),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: p['remplacant'],
                  decoration: const InputDecoration(
                    labelText: 'Remplaçant',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: remplacants.map((r) {
                    return DropdownMenuItem(value: r, child: Text(r));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => p['remplacant'] = value);
                  },
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget inputBox({
    required String title,
    required TextEditingController controller,
    required String suffix,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: 380,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 250,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                labelText: title,
                suffixText: suffix,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget objectifContent() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        inputBox(
          title: 'Objectif volume prévu',
          controller: objectifController,
          suffix: 'pièces',
          color: Colors.red,
          icon: Icons.flag,
        ),
        inputBox(
          title: 'Volume réalisé veille',
          controller: volumeController,
          suffix: 'pcs',
          color: Colors.blueGrey,
          icon: Icons.factory,
        ),
        inputBox(
          title: 'Qualité obtenue veille',
          controller: qualiteController,
          suffix: '%',
          color: Colors.green,
          icon: Icons.verified,
        ),
      ],
    );
  }

  Widget anomaliesContent() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          Colors.red.withOpacity(0.10),
        ),
        columns: const [
          DataColumn(label: Text('Anomalie')),
          DataColumn(label: Text('Opérateur')),
          DataColumn(label: Text('Zone')),
          DataColumn(label: Text('Heure')),
          DataColumn(label: Text('Priorité')),
        ],
        rows: AppData.anomalies.isEmpty
            ? const [
                DataRow(cells: [
                  DataCell(Text('Machine non opérationnelle')),
                  DataCell(Text('Y.C')),
                  DataCell(Text('Production')),
                  DataCell(Text('09:15')),
                  DataCell(Text('Urgent')),
                ]),
              ]
            : AppData.anomalies.map((a) {
                return DataRow(
                  cells: [
                    DataCell(Text(a['anomalie'].toString())),
                    DataCell(Text(a['operateur'].toString())),
                    DataCell(Text(a['zone']?.toString() ?? '-')),
                    DataCell(Text(a['heure'].toString())),
                    const DataCell(Text('Urgent')),
                  ],
                );
              }).toList(),
      ),
    );
  }

  Widget maintenanceContent() {
    return const Column(
      children: [
        ListTile(
          leading: Icon(Icons.build, color: Colors.orange),
          title: Text('Intervention équipement 1'),
          subtitle: Text('Responsable : Maintenance'),
          trailing: Text('Urgent'),
        ),
        ListTile(
          leading: Icon(Icons.factory, color: Colors.blueGrey),
          title: Text('Suivre cadence et arrêts courts'),
          subtitle: Text('Responsable : Leader production'),
          trailing: Text('En cours'),
        ),
      ],
    );
  }

  Widget rapportContent() {
    return Column(
      children: [
        TextField(
          controller: rapportController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Ajouter le rapport du jour destiné au manager...',
            filled: true,
            fillColor: const Color(0xFFF7F7F7),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Rapport du jour envoyé au manager'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.send),
            label: const Text('Rapport du jour envoyé au manager'),
          ),
        ),
      ],
    );
  }

  Widget moodContent() {
    final moods = AppData.moods.values.toList();

    final positif = moods.where((m) => m.contains('Positif')).length;
    final neutre = moods.where((m) => m.contains('Neutre')).length;
    final triste = moods.where((m) => m.contains('Triste')).length;

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        moodChip('😊 Positif', positif, Colors.green),
        moodChip('😐 Neutre', neutre, Colors.orange),
        moodChip('😞 Triste', triste, Colors.red),
      ],
    );
  }

  Widget moodChip(String label, int value, Color color) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget actionsContent() {
    return const Column(
      children: [
        ListTile(
          leading: Icon(Icons.task_alt, color: Colors.green),
          title: Text('Réduire les arrêts machine'),
          subtitle: Text('Responsable : Leader production'),
        ),
        ListTile(
          leading: Icon(Icons.warning_amber_rounded, color: Colors.orange),
          title: Text('Suivi maintenance ligne 2'),
          subtitle: Text('Statut : À suivre'),
        ),
      ],
    );
  }

  Widget checklistContent() {
    final total = AppData.operateurs.length;
    final validees = AppData.checklistDone.values.where((v) => v == true).length;
    final attente = total - validees;

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        miniKpi('Total opérateurs', '$total', Colors.blueGrey, Icons.groups),
        miniKpi('Validées', '$validees', Colors.green, Icons.check_circle),
        miniKpi('En attente', '$attente', Colors.orange, Icons.pending),
      ],
    );
  }

  Widget auditsContent() {
    return const Column(
      children: [
        ListTile(
          leading: Icon(Icons.fact_check, color: Colors.green),
          title: Text('Audit Assemblage'),
          subtitle: Text('Conforme'),
        ),
        ListTile(
          leading: Icon(Icons.warning, color: Colors.orange),
          title: Text('Audit Qualité'),
          subtitle: Text('Point à surveiller'),
        ),
      ],
    );
  }

  Widget miniKpi(String title, String value, Color color, IconData icon) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 34),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.widgets_outlined, size: 70, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Aucun widget affiché',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cliquez sur "+ Ajouter un widget" pour personnaliser la réunion.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: ouvrirAjoutWidget,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un widget'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    objectifController.dispose();
    volumeController.dispose();
    qualiteController.dispose();
    rapportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Column(
        children: [
          topBar(),
          filtresTopBar(),
          Expanded(
            child: widgetsActifs.isEmpty
                ? emptyState()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Wrap(
                          spacing: 26,
                          runSpacing: 26,
                          children: List.generate(
                            widgetsActifs.length,
                            (index) => meetingWidgetCard(
                              widgetsActifs[index],
                              index,
                              constraints.maxWidth,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
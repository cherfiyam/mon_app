import 'package:flutter/material.dart';
import '../app_data.dart';

class OperateurLineSelectionPage extends StatelessWidget {
  final String employeeName;

  const OperateurLineSelectionPage({
    super.key,
    required this.employeeName,
  });

  final List<Map<String, dynamic>> lignes = const [
    {
      'nom': 'Assemblage',
      'icon': Icons.precision_manufacturing,
      'color': Colors.blue,
      'leader': 'Leader Assemblage',
      'technicien': 'Technicien Assemblage',
    },
    {
      'nom': 'Peinture',
      'icon': Icons.format_paint,
      'color': Colors.orange,
      'leader': 'Leader Peinture',
      'technicien': 'Hugo',
    },
    {
      'nom': 'Soudure',
      'icon': Icons.construction,
      'color': Colors.red,
      'leader': 'Leader Soudure',
      'technicien': 'Technicien Soudure',
    },
  ];

  void ouvrirPostes(BuildContext context, Map<String, dynamic> ligne) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OperateurPosteSelectionPage(
          employeeName: employeeName,
          ligne: ligne['nom'],
          leader: ligne['leader'],
          technicien: ligne['technicien'],
        ),
      ),
    );
  }

  Widget ligneBox(BuildContext context, Map<String, dynamic> ligne) {
    return InkWell(
      onTap: () => ouvrirPostes(context, ligne),
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 310,
        height: 235,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: ligne['color'], width: 2),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: ligne['color'],
              child: Icon(ligne['icon'], color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              ligne['nom'],
              style: TextStyle(
                color: ligne['color'],
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Leader : ${ligne['leader']}'),
            Text('Technicien : ${ligne['technicien']}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text('Ligne de production - $employeeName'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Choisir la ligne de production',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 35),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 24,
              runSpacing: 24,
              children: lignes.map((ligne) => ligneBox(context, ligne)).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class OperateurPosteSelectionPage extends StatelessWidget {
  final String employeeName;
  final String ligne;
  final String leader;
  final String technicien;

  const OperateurPosteSelectionPage({
    super.key,
    required this.employeeName,
    required this.ligne,
    required this.leader,
    required this.technicien,
  });

  List<Map<String, dynamic>> get postes {
    if (ligne == 'Peinture') {
      return [
        {
          'nom': 'Presse 1000T',
          'icon': Icons.precision_manufacturing,
          'color': Colors.orange,
        },
        {
          'nom': 'Presse 1800T',
          'icon': Icons.precision_manufacturing,
          'color': Colors.deepOrange,
        },
        {
          'nom': 'Matière première',
          'icon': Icons.inventory_2,
          'color': Colors.brown,
        },
      ];
    }

    if (ligne == 'Assemblage') {
      return [
        {
          'nom': 'Poste Assemblage 1',
          'icon': Icons.build_circle,
          'color': Colors.blue,
        },
        {
          'nom': 'Poste Assemblage 2',
          'icon': Icons.build,
          'color': Colors.indigo,
        },
      ];
    }

    return [
      {
        'nom': 'Robot Soudure 1',
        'icon': Icons.construction,
        'color': Colors.red,
      },
      {
        'nom': 'Robot Soudure 2',
        'icon': Icons.handyman,
        'color': Colors.purple,
      },
    ];
  }

  void ouvrirChecklist(BuildContext context, Map<String, dynamic> poste) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OperateurChecklistByPostePage(
          employeeName: employeeName,
          ligne: ligne,
          leader: leader,
          technicien: technicien,
          poste: poste['nom'],
        ),
      ),
    );
  }

  Widget posteBox(BuildContext context, Map<String, dynamic> poste) {
    return InkWell(
      onTap: () => ouvrirChecklist(context, poste),
      borderRadius: BorderRadius.circular(28),
      child: Container(
        width: 330,
        height: 250,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.black12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(poste['icon'], size: 65, color: poste['color']),
            const SizedBox(height: 18),
            Text(
              poste['nom'],
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sécurité / Machines / Matière',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoLineBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Wrap(
        spacing: 18,
        runSpacing: 12,
        children: [
          Chip(label: Text('Ligne : $ligne')),
          Chip(label: Text('Leader : $leader')),
          Chip(label: Text('Technicien : $technicien')),
          Chip(label: Text('Opérateur : $employeeName')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text('$ligne - Choix du poste'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            infoLineBox(),
            const Text(
              'Choisir le poste de travail',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 35),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 24,
              runSpacing: 24,
              children: postes.map((poste) => posteBox(context, poste)).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class OperateurChecklistByPostePage extends StatefulWidget {
  final String employeeName;
  final String ligne;
  final String leader;
  final String technicien;
  final String poste;

  const OperateurChecklistByPostePage({
    super.key,
    required this.employeeName,
    required this.ligne,
    required this.leader,
    required this.technicien,
    required this.poste,
  });

  @override
  State<OperateurChecklistByPostePage> createState() =>
      _OperateurChecklistByPostePageState();
}

class _OperateurChecklistByPostePageState
    extends State<OperateurChecklistByPostePage> {
  final TextEditingController technicienCommentaireController =
      TextEditingController();

  final Map<String, bool> checked = {};
  final Map<String, bool> photoAdded = {};
  final Map<String, bool> hasProblem = {};
  final Map<String, TextEditingController> comments = {};
  final Map<String, TextEditingController> values = {};

  TextEditingController controller(String key) {
    values.putIfAbsent(key, () => TextEditingController());
    return values[key]!;
  }

  TextEditingController commentController(String key) {
    comments.putIfAbsent(key, () => TextEditingController());
    return comments[key]!;
  }

  List<Map<String, dynamic>> get machines {
    if (widget.poste == 'Presse 1000T') {
      return [
        {
          'nom': 'Machine 1',
          'pression': 'Pression > 12',
          'typePression': 'superieur',
          'valeurPression': 12.0,
          'temperature': 'Température < 80',
          'typeTemperature': 'inferieur',
          'valeurTemperature': 80.0,
        },
        {
          'nom': 'Machine 2',
          'pression': 'Pression < 6',
          'typePression': 'inferieur',
          'valeurPression': 6.0,
          'temperature': 'Température entre 20 et 30',
          'typeTemperature': 'entre',
          'minTemperature': 20.0,
          'maxTemperature': 30.0,
        },
      ];
    }

    if (widget.poste == 'Presse 1800T') {
      return [
        {
          'nom': 'Machine 1',
          'pression': 'Pression < 6',
          'typePression': 'inferieur',
          'valeurPression': 6.0,
          'temperature': 'Température < 75',
          'typeTemperature': 'inferieur',
          'valeurTemperature': 75.0,
        },
        {
          'nom': 'Machine 2',
          'pression': 'Pression > 10',
          'typePression': 'superieur',
          'valeurPression': 10.0,
          'temperature': 'Température < 70',
          'typeTemperature': 'inferieur',
          'valeurTemperature': 70.0,
        },
      ];
    }

    return [
      {
        'nom': 'Machine 1',
        'pression': 'Pression > 8',
        'typePression': 'superieur',
        'valeurPression': 8.0,
        'temperature': 'Température < 60',
        'typeTemperature': 'inferieur',
        'valeurTemperature': 60.0,
      },
    ];
  }

  bool validateValue(String key, String type, double? value, {double? min, double? max}) {
    final input = double.tryParse(controller(key).text.replaceAll(',', '.'));
    if (input == null) return false;

    if (type == 'superieur') return input > value!;
    if (type == 'inferieur') return input < value!;
    if (type == 'entre') return input >= min! && input <= max!;
    return false;
  }

  Widget infoHeaderBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 12,
        children: [
          Chip(label: Text('Ligne : ${widget.ligne}')),
          Chip(label: Text('Poste : ${widget.poste}')),
          Chip(label: Text('Leader : ${widget.leader}')),
          Chip(label: Text('Technicien : ${widget.technicien}')),
          Chip(label: Text('Opérateur : ${widget.employeeName}')),
        ],
      ),
    );
  }

  Widget simpleChecklistCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<String> items,
  }) {
    final completed = items.every((e) => checked['$title-$e'] == true);

    return Container(
      width: 560,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: completed ? Colors.green.withOpacity(0.15) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: completed ? Colors.green : Colors.black12,
          width: completed ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: completed ? Colors.green : color,
                child: Icon(completed ? Icons.check : icon, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: completed ? Colors.green : Colors.red,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...items.map((item) => checklistItem('$title-$item', item, icon, color)),
        ],
      ),
    );
  }

  Widget checklistItem(String key, String item, IconData icon, Color color) {
    final isChecked = checked[key] == true;
    final problem = hasProblem[key] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isChecked ? Colors.green.withOpacity(0.12) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isChecked ? Colors.green : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(isChecked ? Icons.check_circle : icon,
                  color: isChecked ? Colors.green : color, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: CheckboxListTile(
                  value: isChecked,
                  onChanged: (v) => setState(() => checked[key] = v ?? false),
                  title: Text(item),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
            ],
          ),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() => photoAdded[key] = true),
                icon: Icon(
                  photoAdded[key] == true ? Icons.check_circle : Icons.camera_alt,
                  color: photoAdded[key] == true ? Colors.green : null,
                ),
                label: Text(photoAdded[key] == true ? 'Photo ajoutée' : 'Ajouter photo'),
              ),
              const SizedBox(width: 12),
              FilterChip(
                label: const Text('Problème'),
                selected: problem,
                onSelected: (v) => setState(() => hasProblem[key] = v),
              ),
            ],
          ),
          if (problem) ...[
            const SizedBox(height: 10),
            TextField(
              controller: commentController(key),
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Commentaire problème',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget machineChecklistCard() {
    return Container(
      width: 760,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.orange,
                child: Icon(Icons.precision_manufacturing, color: Colors.white),
              ),
              SizedBox(width: 10),
              Text(
                'Machines',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...machines.map(machineCard),
        ],
      ),
    );
  }

  Widget machineCard(Map<String, dynamic> machine) {
    final name = machine['nom'];
    final pressionKey = '$name-pression';
    final temperatureKey = '$name-temperature';
    final generalKey = '$name-general';

    final pressionOk = validateValue(
      pressionKey,
      machine['typePression'],
      machine['valeurPression'],
    );

    final temperatureOk = machine['typeTemperature'] == 'entre'
        ? validateValue(
            temperatureKey,
            'entre',
            null,
            min: machine['minTemperature'],
            max: machine['maxTemperature'],
          )
        : validateValue(
            temperatureKey,
            machine['typeTemperature'],
            machine['valeurTemperature'],
          );

    final generalOk = checked[generalKey] == true;
    final completed = pressionOk && temperatureOk && generalOk;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: completed ? Colors.green.withOpacity(0.12) : const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: completed ? Colors.green : Colors.black12, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(completed ? Icons.check_circle : Icons.settings,
                  color: completed ? Colors.green : Colors.orange, size: 38),
              const SizedBox(width: 10),
              Text(
                name,
                style: TextStyle(
                  color: completed ? Colors.green : Colors.red,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            value: generalOk,
            onChanged: (v) => setState(() => checked[generalKey] = v ?? false),
            title: const Text('Vérifier l’état général de la machine'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  controller: controller(pressionKey),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: machine['pression'],
                    prefixIcon: const Icon(Icons.speed),
                    border: const OutlineInputBorder(),
                    helperText: controller(pressionKey).text.isEmpty
                        ? 'Saisir la pression'
                        : pressionOk
                            ? 'Pression conforme'
                            : 'Pression non conforme',
                    helperStyle: TextStyle(
                      color: pressionOk ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 320,
                child: TextField(
                  controller: controller(temperatureKey),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: machine['temperature'],
                    prefixIcon: const Icon(Icons.thermostat),
                    border: const OutlineInputBorder(),
                    helperText: controller(temperatureKey).text.isEmpty
                        ? 'Saisir la température'
                        : temperatureOk
                            ? 'Température conforme'
                            : 'Température non conforme',
                    helperStyle: TextStyle(
                      color: temperatureOk ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => setState(() => photoAdded['$name-photo'] = true),
            icon: Icon(
              photoAdded['$name-photo'] == true ? Icons.check_circle : Icons.camera_alt,
              color: photoAdded['$name-photo'] == true ? Colors.green : null,
            ),
            label: Text(photoAdded['$name-photo'] == true ? 'Photo machine ajoutée' : 'Ajouter photo machine'),
          ),
        ],
      ),
    );
  }

  bool get allDone {
    final security = [
      'Sécurité-Vérifier les EPI',
      'Sécurité-Vérifier les arrêts d’urgence',
      'Sécurité-Vérifier les protections machine',
    ].every((e) => checked[e] == true);

    final material = [
      'Matière-Vérifier la référence matière',
      'Matière-Vérifier la quantité disponible',
      'Matière-Vérifier la conformité matière',
    ].every((e) => checked[e] == true);

    final machinesOk = machines.every((m) {
      final name = m['nom'];
      final pressionOk = validateValue(
        '$name-pression',
        m['typePression'],
        m['valeurPression'],
      );
      final tempOk = m['typeTemperature'] == 'entre'
          ? validateValue(
              '$name-temperature',
              'entre',
              null,
              min: m['minTemperature'],
              max: m['maxTemperature'],
            )
          : validateValue(
              '$name-temperature',
              m['typeTemperature'],
              m['valeurTemperature'],
            );

      return checked['$name-general'] == true && pressionOk && tempOk;
    });

    return security && material && machinesOk;
  }

  Widget technicianValidationBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: allDone ? Colors.green.withOpacity(0.08) : Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: allDone ? Colors.green : Colors.orange),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Technicien : ${widget.technicien}'),
          Text('Leader : ${widget.leader}'),
          const SizedBox(height: 12),
          TextField(
            controller: technicienCommentaireController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Commentaire technicien pour le leader',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  void validerChecklists() {
    if (!allDone) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez compléter toutes les checklists et conditions machines'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    AppData.checklistDone[widget.employeeName] = true;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Checklists validées pour ${widget.employeeName}'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
    Navigator.pop(context);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    technicienCommentaireController.dispose();
    for (final c in comments.values) {
      c.dispose();
    }
    for (final c in values.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text('${widget.poste} - Checklists'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            infoHeaderBox(),
            const Text(
              'Checklists à remplir',
              style: TextStyle(
                color: Colors.red,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 22,
                runSpacing: 22,
                children: [
                  simpleChecklistCard(
                    title: 'Sécurité',
                    icon: Icons.health_and_safety,
                    color: Colors.red,
                    items: const [
                      'Vérifier les EPI',
                      'Vérifier les arrêts d’urgence',
                      'Vérifier les protections machine',
                    ],
                  ),
                  machineChecklistCard(),
                  simpleChecklistCard(
                    title: 'Matière',
                    icon: Icons.inventory,
                    color: Colors.brown,
                    items: const [
                      'Vérifier la référence matière',
                      'Vérifier la quantité disponible',
                      'Vérifier la conformité matière',
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            technicianValidationBox(),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: validerChecklists,
                icon: const Icon(Icons.check_circle),
                label: const Text(
                  'Valider les checklists',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
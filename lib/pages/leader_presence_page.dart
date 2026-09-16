import 'package:flutter/material.dart';
import '../app_data.dart';

class LeaderPresencePage extends StatefulWidget {
  const LeaderPresencePage({super.key});

  @override
  State<LeaderPresencePage> createState() => _LeaderPresencePageState();
}

class _LeaderPresencePageState extends State<LeaderPresencePage> {
  final TextEditingController commentaireController = TextEditingController();

  final List<String> postes = [
    'Tous les postes',
    'Poste Assemblage',
    'Poste Qualité',
    'Poste Maintenance',
    'Poste Logistique',
  ];

  final List<String> equipes = ['Équipe A', 'Équipe B', 'Équipe C'];
  final List<String> periodes = ['Matin', 'Soir'];

  String posteSelected = 'Tous les postes';
  String equipeSelected = 'Équipe A';
  String periodeSelected = 'Matin';

  final List<Map<String, dynamic>> widgetsDisponibles = [
    {'id': 'presence', 'titre': 'Présence', 'icon': Icons.groups},
    {'id': 'volume', 'titre': 'Volume', 'icon': Icons.show_chart},
    {'id': 'qualite', 'titre': 'Qualité', 'icon': Icons.verified},
    {'id': 'mood', 'titre': 'Mood', 'icon': Icons.mood},
    {'id': 'audits', 'titre': 'Audits', 'icon': Icons.fact_check},
    {'id': 'checklists', 'titre': 'Checklists', 'icon': Icons.checklist},
    {'id': 'anomalies', 'titre': 'Anomalies', 'icon': Icons.warning},
    {'id': 'commentaires', 'titre': 'Commentaires', 'icon': Icons.comment},
  ];

  final List<Map<String, dynamic>> widgetsDansReunion = [];

  Color colorWidget(String id) {
    switch (id) {
      case 'presence':
        return Colors.blue;
      case 'volume':
        return Colors.green;
      case 'qualite':
        return Colors.teal;
      case 'mood':
        return Colors.orange;
      case 'audits':
        return Colors.purple;
      case 'checklists':
        return Colors.indigo;
      case 'anomalies':
        return Colors.red;
      case 'commentaires':
        return Colors.blueGrey;
      default:
        return Colors.red;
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
    return Wrap(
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
    );
  }

  Widget widgetDisponible(Map<String, dynamic> widget) {
    return Draggable<Map<String, dynamic>>(
      data: widget,
      feedback: Material(
        color: Colors.transparent,
        child: Opacity(
          opacity: 0.85,
          child: widgetPaletteItem(widget, dragging: true),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.35,
        child: widgetPaletteItem(widget),
      ),
      child: widgetPaletteItem(widget),
    );
  }

  Widget widgetPaletteItem(Map<String, dynamic> widget, {bool dragging = false}) {
    final id = widget['id'];
    return Container(
      width: 210,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dragging ? Colors.red.withOpacity(0.10) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorWidget(id),
            child: Icon(widget['icon'], color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget['titre'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Icon(Icons.drag_indicator, color: Colors.grey),
        ],
      ),
    );
  }

  void ajouterDansReunion(Map<String, dynamic> widget) {
    setState(() {
      widgetsDansReunion.add(Map<String, dynamic>.from(widget));
    });
  }

  void supprimerWidget(int index) {
    setState(() {
      widgetsDansReunion.removeAt(index);
    });
  }

  void dupliquerWidget(int index) {
    setState(() {
      final copie = Map<String, dynamic>.from(widgetsDansReunion[index]);
      widgetsDansReunion.insert(index + 1, copie);
    });
  }

  Widget grandeBoxReunion() {
    return DragTarget<Map<String, dynamic>>(
      onAcceptWithDetails: (details) {
        ajouterDansReunion(details.data);
      },
      builder: (context, candidateData, rejectedData) {
        final isHover = candidateData.isNotEmpty;

        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 650),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isHover ? Colors.red.withOpacity(0.04) : Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isHover ? Colors.red : Colors.black12,
              width: isHover ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.red,
                    child: Icon(Icons.groups, color: Colors.white),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Réunion matinale',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Glissez les widgets ici pour construire l’écran de réunion.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (widgetsDansReunion.isEmpty)
                Container(
                  height: 420,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.black26,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_box_outlined, size: 70, color: Colors.grey),
                        SizedBox(height: 14),
                        Text(
                          'Glissez un widget ici',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Présence, Volume, Qualité, Mood, Audits, Checklists, Anomalies...',
                          style: TextStyle(color: Colors.black45),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 22,
                  runSpacing: 22,
                  children: List.generate(
                    widgetsDansReunion.length,
                    (index) => widgetDansLaBox(
                      widgetsDansReunion[index],
                      index,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget widgetDansLaBox(Map<String, dynamic> widget, int index) {
    final id = widget['id'];

    return Container(
      width: id == 'commentaires' || id == 'anomalies' ? 620 : 300,
      height: id == 'commentaires' || id == 'anomalies' ? 280 : 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.drag_indicator, color: Colors.grey),
              const SizedBox(width: 6),
              CircleAvatar(
                radius: 18,
                backgroundColor: colorWidget(id),
                child: Icon(widget['icon'], color: Colors.white, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget['titre'],
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Dupliquer',
                icon: const Icon(Icons.copy, color: Colors.blue),
                onPressed: () => dupliquerWidget(index),
              ),
              IconButton(
                tooltip: 'Supprimer',
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: () => supprimerWidget(index),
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

  Widget miniKpi(String title, String value, Color color, IconData icon) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget contenuWidget(String id) {
    switch (id) {
      case 'presence':
        final total = AppData.operateurs.length;
        final presents = AppData.operateurs
            .where((op) => op['statut'].toString() == 'Actif')
            .length;
        final absents = total - presents;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            miniKpi('Présents', '$presents', Colors.green, Icons.person),
            miniKpi('Absents', '$absents', Colors.red, Icons.person_off),
          ],
        );

      case 'volume':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Production du jour'),
            const SizedBox(height: 6),
            const Text(
              '970',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const Text('Objectif : 1120 unités'),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: 0.87,
              minHeight: 14,
              backgroundColor: Colors.grey.shade200,
              color: Colors.green,
            ),
          ],
        );

      case 'qualite':
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            miniKpi('Qualité', '95%', Colors.green, Icons.verified),
            miniKpi('Défauts', '8', Colors.orange, Icons.error),
          ],
        );

      case 'mood':
        final moods = AppData.moods.values.toList();
        final positif = moods.where((m) => m.contains('Positif')).length;
        final neutre = moods.where((m) => m.contains('Neutre')).length;
        final triste = moods.where((m) => m.contains('Triste')).length;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            miniKpi('😊', '$positif', Colors.green, Icons.mood),
            miniKpi('😐', '$neutre', Colors.orange, Icons.sentiment_neutral),
            miniKpi('😞', '$triste', Colors.red, Icons.sentiment_dissatisfied),
          ],
        );

      case 'audits':
        return const Column(
          children: [
            ListTile(
              leading: Icon(Icons.check_circle, color: Colors.green),
              title: Text('Audit Assemblage'),
              subtitle: Text('Conforme'),
            ),
            ListTile(
              leading: Icon(Icons.warning, color: Colors.orange),
              title: Text('Audit Qualité'),
              subtitle: Text('À surveiller'),
            ),
          ],
        );

      case 'checklists':
        final total = AppData.operateurs.length;
        final validees =
            AppData.checklistDone.values.where((v) => v == true).length;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            miniKpi('Total', '$total', Colors.blueGrey, Icons.checklist),
            miniKpi('Validées', '$validees', Colors.green, Icons.check_circle),
          ],
        );

      case 'anomalies':
        if (AppData.anomalies.isEmpty) {
          return const ListTile(
            leading: Icon(Icons.check_circle, color: Colors.green),
            title: Text('Aucune anomalie en cours'),
          );
        }
        return Column(
          children: AppData.anomalies.map((a) {
            return ListTile(
              leading: const Icon(Icons.warning, color: Colors.red),
              title: Text(a['anomalie'].toString()),
              subtitle: Text('${a['operateur'] ?? '-'} · ${a['zone'] ?? '-'}'),
            );
          }).toList(),
        );

      case 'commentaires':
        return TextField(
          controller: commentaireController,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Ajouter le commentaire de la réunion...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );

      default:
        return const Text('Widget inconnu');
    }
  }

  void validerReunion() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Réunion validée'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    commentaireController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Lancer réunion'),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: validerReunion,
            icon: const Icon(Icons.check_circle, color: Colors.green),
            label: const Text(
              'Valider réunion',
              style: TextStyle(color: Colors.green),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            filtresTopBar(),
            const SizedBox(height: 24),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 240,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Widgets disponibles',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...widgetsDisponibles.map(widgetDisponible),
                    ],
                  ),
                ),

                const SizedBox(width: 24),

                Expanded(
                  child: grandeBoxReunion(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
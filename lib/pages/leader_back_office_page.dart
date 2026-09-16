import 'package:flutter/material.dart';
import '../app_data.dart';

class LeaderBackOfficePage extends StatefulWidget {
  const LeaderBackOfficePage({super.key});

  @override
  State<LeaderBackOfficePage> createState() => _LeaderBackOfficePageState();
}

class _LeaderBackOfficePageState extends State<LeaderBackOfficePage> {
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
    {'id': 'barres', 'titre': 'Graphe Barres', 'icon': Icons.bar_chart},
    {'id': 'courbe', 'titre': 'Graphe Courbe', 'icon': Icons.show_chart},
    {'id': 'jauge', 'titre': 'Jauge Performance', 'icon': Icons.speed},
    {'id': 'volume', 'titre': 'Volume', 'icon': Icons.factory},
    {'id': 'qualite', 'titre': 'Qualité', 'icon': Icons.verified},
    {'id': 'presence', 'titre': 'Présence', 'icon': Icons.groups},
    {'id': 'mood', 'titre': 'Mood équipe', 'icon': Icons.mood},
    {'id': 'checklists', 'titre': 'Checklists', 'icon': Icons.checklist},
    {'id': 'anomalies', 'titre': 'Anomalies', 'icon': Icons.warning},
    {'id': 'incidents', 'titre': 'Incidents', 'icon': Icons.timer},
    {'id': 'zones', 'titre': 'Postes par zone', 'icon': Icons.map},
  ];

  final List<Map<String, dynamic>> widgetsDashboard = [];

  Color colorWidget(String id) {
    switch (id) {
      case 'barres':
        return Colors.blue;
      case 'courbe':
        return Colors.green;
      case 'jauge':
        return Colors.orange;
      case 'volume':
        return Colors.teal;
      case 'qualite':
        return Colors.green;
      case 'presence':
        return Colors.blueGrey;
      case 'mood':
        return Colors.pink;
      case 'checklists':
        return Colors.indigo;
      case 'anomalies':
        return Colors.red;
      case 'incidents':
        return Colors.deepOrange;
      case 'zones':
        return Colors.purple;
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
      width: 220,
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

  void ajouterDansDashboard(Map<String, dynamic> widget) {
    setState(() {
      widgetsDashboard.add(Map<String, dynamic>.from(widget));
    });
  }

  void supprimerWidget(int index) {
    setState(() {
      widgetsDashboard.removeAt(index);
    });
  }

  void dupliquerWidget(int index) {
    setState(() {
      final copie = Map<String, dynamic>.from(widgetsDashboard[index]);
      widgetsDashboard.insert(index + 1, copie);
    });
  }

  Widget grandeBoxDashboard() {
    return DragTarget<Map<String, dynamic>>(
      onAcceptWithDetails: (details) {
        ajouterDansDashboard(details.data);
      },
      builder: (context, candidateData, rejectedData) {
        final isHover = candidateData.isNotEmpty;

        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 680),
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
                    child: Icon(Icons.dashboard, color: Colors.white),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dashboard',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Glissez les widgets ici : graphes, jauges, KPI et tableaux.',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (widgetsDashboard.isEmpty)
                Container(
                  height: 430,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.black26),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.dashboard_customize, size: 75, color: Colors.grey),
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
                          'Barres, courbe, jauge, volume, qualité, présence...',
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
                    widgetsDashboard.length,
                    (index) => widgetDansDashboard(
                      widgetsDashboard[index],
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

  Widget widgetDansDashboard(Map<String, dynamic> widget, int index) {
    final id = widget['id'];
    final bool grand = id == 'barres' ||
        id == 'courbe' ||
        id == 'zones' ||
        id == 'anomalies';

    return Container(
      width: grand ? 620 : 300,
      height: grand ? 310 : 230,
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
      case 'barres':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Production par poste',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  bar('Assemblage', 90, Colors.blue),
                  bar('Qualité', 130, Colors.green),
                  bar('Maintenance', 70, Colors.orange),
                  bar('Logistique', 110, Colors.purple),
                ],
              ),
            ),
          ],
        );

      case 'courbe':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tendance performance',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              width: double.infinity,
              child: CustomPaint(
                painter: LineDashboardPainter(),
              ),
            ),
          ],
        );

      case 'jauge':
        return Center(
          child: Column(
            children: [
              const SizedBox(height: 14),
              SizedBox(
                width: 110,
                height: 110,
                child: CircularProgressIndicator(
                  value: 0.82,
                  strokeWidth: 13,
                  backgroundColor: Colors.grey.shade200,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '82%',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const Text(
                'Performance globale',
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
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
              color: Colors.teal,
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
            title: Text('Aucune anomalie ouverte'),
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

      case 'incidents':
        final total = AppData.incidents.length;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            miniKpi('Incidents', '$total', Colors.red, Icons.timer),
            miniKpi('Résolus', '$total', Colors.green, Icons.check_circle),
          ],
        );

      case 'zones':
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              Colors.red.withOpacity(0.10),
            ),
            columns: const [
              DataColumn(label: Text('Poste')),
              DataColumn(label: Text('Zone')),
            ],
            rows: AppData.postesZones.map((item) {
              return DataRow(
                cells: [
                  DataCell(Text(item['poste'].toString())),
                  DataCell(Text(item['zone'].toString())),
                ],
              );
            }).toList(),
          ),
        );

      default:
        return const Text('Widget inconnu');
    }
  }

  Widget bar(String label, double height, Color color) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: height,
            width: 38,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  void sauvegarderDashboard() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Disposition du dashboard sauvegardée'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: sauvegarderDashboard,
            icon: const Icon(Icons.save, color: Colors.green),
            label: const Text(
              'Sauvegarder',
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
                  width: 250,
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
                  child: grandeBoxDashboard(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LineDashboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey.withOpacity(0.25)
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = Colors.green
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    for (int i = 1; i <= 4; i++) {
      final y = size.height * i / 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = [
      Offset(0, size.height * 0.80),
      Offset(size.width * 0.20, size.height * 0.65),
      Offset(size.width * 0.40, size.height * 0.45),
      Offset(size.width * 0.60, size.height * 0.55),
      Offset(size.width * 0.80, size.height * 0.28),
      Offset(size.width, size.height * 0.18),
    ];

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }

    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = Colors.green;
    for (final p in points) {
      canvas.drawCircle(p, 5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
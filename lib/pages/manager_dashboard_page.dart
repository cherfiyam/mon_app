import 'package:flutter/material.dart';
import 'manager_reports_page.dart';

class ManagerDashboardPage extends StatefulWidget {
  const ManagerDashboardPage({super.key});

  @override
  State<ManagerDashboardPage> createState() => _ManagerDashboardPageState();
}

class _ManagerDashboardPageState extends State<ManagerDashboardPage> {
  String selectedPeriod = 'Semaine';
  String selectedZone = 'Zone A';

  final TextEditingController zoneController = TextEditingController();
  final TextEditingController leaderController = TextEditingController();
  final TextEditingController operatorsController = TextEditingController();

  final List<String> periods = ['Semaine', 'Mois', 'Année', '5 ans'];

  final List<String> zones = ['Zone A', 'Zone B', 'Zone C'];

  final Map<String, Map<String, dynamic>> zonesData = {
    'Zone A': {
      'leader': 'Yamina C.',
      'operateurs': ['Ahmed B.', 'Sarah M.', 'Mehdi K.'],
    },
    'Zone B': {
      'leader': 'Nora D.',
      'operateurs': ['Lucas P.', 'Camille R.', 'Hugo L.'],
    },
    'Zone C': {
      'leader': 'Karim L.',
      'operateurs': ['Inès T.', 'Thomas G.', 'Lina M.'],
    },
  };

  void createZone() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Créer une zone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: zoneController,
              decoration: const InputDecoration(labelText: 'Nom zone'),
            ),
            TextField(
              controller: leaderController,
              decoration: const InputDecoration(labelText: 'Leader'),
            ),
            TextField(
              controller: operatorsController,
              decoration: const InputDecoration(
                labelText: 'Opérateurs séparés par virgule',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              zoneController.clear();
              leaderController.clear();
              operatorsController.clear();
              Navigator.pop(context);
            },
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final zone = zoneController.text.trim();
              final leader = leaderController.text.trim();
              final operators = operatorsController.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();

              if (zone.isNotEmpty) {
                setState(() {
                  zones.add(zone);
                  selectedZone = zone;
                  zonesData[zone] = {
                    'leader': leader.isEmpty ? 'Leader à définir' : leader,
                    'operateurs':
                        operators.isEmpty ? ['Opérateur à définir'] : operators,
                  };
                });
              }

              zoneController.clear();
              leaderController.clear();
              operatorsController.clear();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  Widget cardBox({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget infoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 88,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget graphCard({
    required String title,
    required String subtitle,
    required CustomPainter painter,
  }) {
    return Container(
      height: 360,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$subtitle | $selectedPeriod | $selectedZone',
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black12),
              ),
              child: CustomPaint(
                painter: painter,
                child: Container(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget filtersBox() {
    final data = zonesData[selectedZone]!;

    return cardBox(
      title: 'Filtres BO Manager',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: periods.map((period) {
              final selected = selectedPeriod == period;

              return ChoiceChip(
                label: Text(period),
                selected: selected,
                selectedColor: Colors.red,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (_) {
                  setState(() {
                    selectedPeriod = period;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedZone,
                  decoration: InputDecoration(
                    labelText: 'Choisir une zone',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  items: zones.map((zone) {
                    return DropdownMenuItem(
                      value: zone,
                      child: Text(zone),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedZone = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: createZone,
                icon: const Icon(Icons.add),
                label: const Text('Créer zone'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              infoCard(
                title: 'Leader',
                value: data['leader'].toString(),
                icon: Icons.person,
                color: Colors.red,
              ),
              const SizedBox(width: 12),
              infoCard(
                title: 'Opérateurs',
                value: (data['operateurs'] as List).join(', '),
                icon: Icons.groups,
                color: Colors.blueGrey,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget moodTable() {
    return cardBox(
      title: 'Mood moyen opérateurs par mois',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            Colors.red.withOpacity(0.10),
          ),
          columns: const [
            DataColumn(label: Text('Opérateur')),
            DataColumn(label: Text('Janvier')),
            DataColumn(label: Text('Février')),
            DataColumn(label: Text('Mars')),
            DataColumn(label: Text('Avril')),
          ],
          rows: const [
            DataRow(cells: [
              DataCell(Text('Yamina C.')),
              DataCell(Text('😀 Positif')),
              DataCell(Text('😀 Positif')),
              DataCell(Text('🙂 Neutre')),
              DataCell(Text('😀 Positif')),
            ]),
            DataRow(cells: [
              DataCell(Text('Ahmed B.')),
              DataCell(Text('🙂 Neutre')),
              DataCell(Text('😀 Positif')),
              DataCell(Text('😀 Positif')),
              DataCell(Text('🙂 Neutre')),
            ]),
            DataRow(cells: [
              DataCell(Text('Sarah M.')),
              DataCell(Text('😐 Moyen')),
              DataCell(Text('🙂 Neutre')),
              DataCell(Text('😀 Positif')),
              DataCell(Text('😐 Moyen')),
            ]),
            DataRow(cells: [
              DataCell(Text('Mehdi K.')),
              DataCell(Text('😀 Positif')),
              DataCell(Text('😀 Positif')),
              DataCell(Text('😐 Moyen')),
              DataCell(Text('😀 Positif')),
            ]),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    zoneController.dispose();
    leaderController.dispose();
    operatorsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Dashboard Manager'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vue globale production',
              style: TextStyle(
                color: Colors.red,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Analyse par zone, période, pièces, anomalies et mood opérateurs.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ManagerReportsPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.description),
                label: const Text(
                  'Voir les rapports du jour',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            filtersBox(),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: graphCard(
                    title: 'Pièces prévues / réalisées',
                    subtitle: 'Graphe normal production',
                    painter: PiecesPainter(),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: graphCard(
                    title: 'Anomalies globales manager',
                    subtitle: 'Toutes zones',
                    painter: GlobalAnomalyPainter(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: graphCard(
                    title: 'Anomalies par urgence',
                    subtitle: 'Urgent / moyen / faible',
                    painter: UrgencyAnomalyPainter(),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: graphCard(
                    title: 'Mood opérateurs',
                    subtitle: 'Positif / neutre / négatif',
                    painter: MoodPainter(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            graphCard(
              title: 'Graphe GAP Performance',
              subtitle: 'Rouge : Volume | Bleu : Qualité | Orange : GAP',
              painter: GapPerformancePainter(),
            ),
            const SizedBox(height: 18),
            moodTable(),
          ],
        ),
      ),
    );
  }
}

void drawAxis(Canvas canvas, Size size) {
  final axis = Paint()
    ..color = Colors.black
    ..strokeWidth = 2;

  const left = 55.0;
  final bottom = size.height - 45;
  final right = size.width - 30;

  canvas.drawLine(const Offset(left, 30), Offset(left, bottom), axis);
  canvas.drawLine(Offset(left, bottom), Offset(right, bottom), axis);
}

void drawGrid(Canvas canvas, Size size) {
  final grid = Paint()
    ..color = Colors.black.withOpacity(0.08)
    ..strokeWidth = 1;

  const left = 55.0;
  final bottom = size.height - 45;
  final right = size.width - 30;
  const top = 30.0;

  for (int i = 1; i <= 4; i++) {
    final y = bottom - ((bottom - top) / 4 * i);
    canvas.drawLine(Offset(left, y), Offset(right, y), grid);
  }
}

void drawText(Canvas canvas, String text, Offset offset, Color color) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    ),
    textDirection: TextDirection.ltr,
  );

  tp.layout();
  tp.paint(canvas, offset);
}

void drawTime(Canvas canvas, Size size) {
  final bottom = size.height - 45;
  final right = size.width - 30;
  const left = 55.0;

  final labels = ['S1', 'S2', 'S3', 'S4', 'S5'];
  final step = (right - left) / 4;

  for (int i = 0; i < labels.length; i++) {
    drawText(
      canvas,
      labels[i],
      Offset(left + i * step - 5, bottom + 10),
      Colors.black,
    );
  }

  drawText(canvas, 'Temps', Offset(right - 50, bottom + 26), Colors.black);
}

class PiecesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    drawGrid(canvas, size);
    drawAxis(canvas, size);
    drawTime(canvas, size);

    final plannedPaint = Paint()..color = Colors.red;
    final donePaint = Paint()..color = Colors.blue;

    final List<double> planned = [130.0, 160.0, 145.0, 180.0, 170.0];
    final List<double> done = [110.0, 140.0, 125.0, 150.0, 160.0];

    final bottom = size.height - 45;
    const startX = 75.0;
    final step = (size.width - 150) / 5;
    const barWidth = 22.0;

    for (int i = 0; i < planned.length; i++) {
      final x = startX + i * step;

      canvas.drawRect(
        Rect.fromLTWH(x, bottom - planned[i], barWidth, planned[i]),
        plannedPaint,
      );

      canvas.drawRect(
        Rect.fromLTWH(x + 30, bottom - done[i], barWidth, done[i]),
        donePaint,
      );
    }

    drawText(canvas, 'Prévu', Offset(size.width - 115, 30), Colors.red);
    drawText(canvas, 'Réalisé', Offset(size.width - 115, 50), Colors.blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GlobalAnomalyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    drawGrid(canvas, size);
    drawAxis(canvas, size);
    drawTime(canvas, size);

    final red = Paint()..color = Colors.red;

    final List<double> values = [60.0, 95.0, 75.0, 120.0, 90.0];

    final bottom = size.height - 45;
    const startX = 85.0;
    final step = (size.width - 150) / 5;
    const barWidth = 34.0;

    for (int i = 0; i < values.length; i++) {
      final x = startX + i * step;

      canvas.drawRect(
        Rect.fromLTWH(x, bottom - values[i], barWidth, values[i]),
        red,
      );
    }

    drawText(
      canvas,
      'Total anomalies',
      Offset(size.width - 145, 30),
      Colors.red,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class UrgencyAnomalyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    drawGrid(canvas, size);
    drawAxis(canvas, size);
    drawTime(canvas, size);

    final red = Paint()..color = Colors.red;
    final orange = Paint()..color = Colors.orange;
    final green = Paint()..color = Colors.green;

    final List<double> urgent = [140.0, 170.0, 150.0, 180.0, 160.0];
    final List<double> medium = [100.0, 120.0, 110.0, 130.0, 115.0];
    final List<double> low = [55.0, 65.0, 60.0, 70.0, 58.0];

    final bottom = size.height - 45;
    const startX = 65.0;
    final step = (size.width - 150) / 5;
    const barWidth = 17.0;

    for (int i = 0; i < urgent.length; i++) {
      final x = startX + i * step;

      canvas.drawRect(
        Rect.fromLTWH(x, bottom - urgent[i], barWidth, urgent[i]),
        red,
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 23, bottom - medium[i], barWidth, medium[i]),
        orange,
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 46, bottom - low[i], barWidth, low[i]),
        green,
      );
    }

    drawText(canvas, 'Urgent', Offset(size.width - 120, 30), Colors.red);
    drawText(canvas, 'Moyen', Offset(size.width - 120, 50), Colors.orange);
    drawText(canvas, 'Faible', Offset(size.width - 120, 70), Colors.green);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MoodPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    drawGrid(canvas, size);
    drawAxis(canvas, size);
    drawTime(canvas, size);

    final green = Paint()..color = Colors.green;
    final orange = Paint()..color = Colors.orange;
    final red = Paint()..color = Colors.red;

    final List<double> positive = [160.0, 170.0, 150.0, 165.0, 155.0];
    final List<double> neutral = [90.0, 80.0, 100.0, 95.0, 88.0];
    final List<double> negative = [35.0, 40.0, 30.0, 38.0, 32.0];

    final bottom = size.height - 45;
    const startX = 65.0;
    final step = (size.width - 150) / 5;
    const barWidth = 17.0;

    for (int i = 0; i < positive.length; i++) {
      final x = startX + i * step;

      canvas.drawRect(
        Rect.fromLTWH(x, bottom - positive[i], barWidth, positive[i]),
        green,
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 23, bottom - neutral[i], barWidth, neutral[i]),
        orange,
      );
      canvas.drawRect(
        Rect.fromLTWH(x + 46, bottom - negative[i], barWidth, negative[i]),
        red,
      );
    }

    drawText(canvas, 'Positif', Offset(size.width - 120, 30), Colors.green);
    drawText(canvas, 'Neutre', Offset(size.width - 120, 50), Colors.orange);
    drawText(canvas, 'Négatif', Offset(size.width - 120, 70), Colors.red);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GapPerformancePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    drawGrid(canvas, size);
    drawAxis(canvas, size);
    drawTime(canvas, size);

    final volumePaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final qualityPaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final gapPaint = Paint()
      ..color = Colors.orange
      ..strokeWidth = 3;

    final dotPaint = Paint()
      ..color = Colors.orange
      ..style = PaintingStyle.fill;

    const left = 55.0;
    final right = size.width - 30;
    final bottom = size.height - 45;
    const top = 30.0;

    double getX(int index) {
      return left + ((right - left) / 4) * index;
    }

    double getY(double value) {
      return bottom - ((bottom - top) * value);
    }

    final volumePoints = [
      Offset(getX(0), getY(0.22)),
      Offset(getX(1), getY(0.32)),
      Offset(getX(2), getY(0.42)),
      Offset(getX(3), getY(0.52)),
      Offset(getX(4), getY(0.62)),
    ];

    final qualityPoints = [
      Offset(getX(0), getY(0.15)),
      Offset(getX(1), getY(0.70)),
      Offset(getX(2), getY(0.90)),
      Offset(getX(3), getY(0.42)),
      Offset(getX(4), getY(0.48)),
    ];

    final volumePath = Path()
      ..moveTo(volumePoints.first.dx, volumePoints.first.dy);

    for (int i = 1; i < volumePoints.length; i++) {
      volumePath.lineTo(volumePoints[i].dx, volumePoints[i].dy);
    }

    final qualityPath = Path()
      ..moveTo(qualityPoints.first.dx, qualityPoints.first.dy);

    for (int i = 1; i < qualityPoints.length; i++) {
      qualityPath.lineTo(qualityPoints[i].dx, qualityPoints[i].dy);
    }

    canvas.drawPath(volumePath, volumePaint);
    canvas.drawPath(qualityPath, qualityPaint);

    drawGap(canvas, gapPaint, dotPaint, volumePoints[2], qualityPoints[2]);
    drawGap(canvas, gapPaint, dotPaint, volumePoints[3], qualityPoints[3]);

    drawText(canvas, 'Rouge : Volume', const Offset(65, 8), Colors.red);
    drawText(canvas, 'Bleu : Qualité', const Offset(190, 8), Colors.blue);
    drawText(canvas, 'Orange : GAP', const Offset(320, 8), Colors.orange);

    drawText(
      canvas,
      'Volume',
      Offset(right - 70, volumePoints.last.dy - 18),
      Colors.red,
    );

    drawText(
      canvas,
      'Qualité',
      Offset(right - 70, qualityPoints.last.dy - 5),
      Colors.blue,
    );
  }

  void drawGap(
    Canvas canvas,
    Paint gapPaint,
    Paint dotPaint,
    Offset p1,
    Offset p2,
  ) {
    final x = p1.dx;
    final topPoint = p1.dy < p2.dy ? p1 : p2;
    final bottomPoint = p1.dy > p2.dy ? p1 : p2;

    canvas.drawLine(
      Offset(x, topPoint.dy),
      Offset(x, bottomPoint.dy),
      gapPaint,
    );

    canvas.drawCircle(Offset(x, topPoint.dy), 5, dotPaint);
    canvas.drawCircle(Offset(x, bottomPoint.dy), 5, dotPaint);

    drawText(
      canvas,
      'GAP',
      Offset(x + 8, (topPoint.dy + bottomPoint.dy) / 2 - 8),
      Colors.orange,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
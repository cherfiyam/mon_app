import 'package:flutter/material.dart';
import '../app_data.dart';

class LeaderAnomaliesPage extends StatefulWidget {
  const LeaderAnomaliesPage({super.key});

  @override
  State<LeaderAnomaliesPage> createState() => _LeaderAnomaliesPageState();
}

class _LeaderAnomaliesPageState extends State<LeaderAnomaliesPage> {
  Widget badge(String text) {
    Color color = Colors.grey;

    if (text == 'Urgent' || text == 'Ouvert') color = Colors.red;
    if (text == 'Moyenne' || text == 'En cours') color = Colors.orange;
    if (text == 'Faible' || text == 'Clôturé') color = Colors.green;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget resolutionBadge(String priorite) {
    if (priorite == 'Urgent') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          '⭐ À résoudre',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    }

    if (priorite == 'Moyenne') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.orange,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          '🔧 Planifier',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Text(
        '📋 À suivre',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget statsCard(String title, String value, IconData icon, Color color) {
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
          Column(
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
        ],
      ),
    );
  }

  void deleteAnomalie(int index) {
    setState(() {
      AppData.anomaliesProduction.removeAt(index);
    });
  }

  Widget serviceDropdown(Map<String, dynamic> a) {
    final services = [
      'Aucun',
      'Maintenance',
      'Qualité',
      'Sécurité',
      'Méthodes',
      'Production',
    ];

    final currentValue = services.contains(a['service'])
        ? a['service'].toString()
        : 'Aucun';

    return DropdownButton<String>(
      value: currentValue,
      items: services.map((service) {
        return DropdownMenuItem(
          value: service,
          child: Text(service),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          a['service'] = value ?? 'Aucun';
        });
      },
    );
  }

  Widget anomaliesTable() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            Colors.red.withOpacity(0.10),
          ),
          columns: const [
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Ligne')),
            DataColumn(label: Text('Modèle')),
            DataColumn(label: Text('Poste')),
            DataColumn(label: Text('Problème')),
            DataColumn(label: Text('Commentaire')),
            DataColumn(label: Text('Action à faire')),
            DataColumn(label: Text('Priorité')),
            DataColumn(label: Text('Résolution')),
            DataColumn(label: Text('Service appelé')),
            DataColumn(label: Text('Statut')),
            DataColumn(label: Text('Déclaré par')),
            DataColumn(label: Text('Supprimer')),
          ],
          rows: List.generate(AppData.anomaliesProduction.length, (index) {
            final a = AppData.anomaliesProduction[index];

            a['service'] ??= 'Aucun';

            return DataRow(
              cells: [
                DataCell(Text(a['date'].toString())),
                DataCell(Text(a['ligne'].toString())),
                DataCell(Text(a['modele'].toString())),
                DataCell(Text(a['poste'].toString())),
                DataCell(
                  Text(
                    a['probleme'].toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(Text(a['commentaire'].toString())),
                DataCell(Text(a['action'].toString())),
                DataCell(badge(a['priorite'].toString())),
                DataCell(resolutionBadge(a['priorite'].toString())),
                DataCell(serviceDropdown(a)),
                DataCell(badge(a['statut'].toString())),
                DataCell(Text(a['declarePar'].toString())),
                DataCell(
                  IconButton(
                    onPressed: () => deleteAnomalie(index),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ouverts = AppData.anomaliesProduction
        .where((a) => a['statut'] == 'Ouvert')
        .length;

    final enCours = AppData.anomaliesProduction
        .where((a) => a['statut'] == 'En cours')
        .length;

    final urgents = AppData.anomaliesProduction
        .where((a) => a['priorite'] == 'Urgent')
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Leader - Anomalies'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Suivi des anomalies',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Les anomalies déclarées par les opérateurs apparaissent automatiquement ici.',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 28),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                statsCard(
                  'Ouvertes',
                  ouverts.toString(),
                  Icons.warning,
                  Colors.red,
                ),
                statsCard(
                  'En cours',
                  enCours.toString(),
                  Icons.sync,
                  Colors.orange,
                ),
                statsCard(
                  'Urgentes',
                  urgents.toString(),
                  Icons.priority_high,
                  Colors.deepOrange,
                ),
              ],
            ),
            const SizedBox(height: 28),
            anomaliesTable(),
          ],
        ),
      ),
    );
  }
}
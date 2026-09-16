import 'package:flutter/material.dart';
import '../app_data.dart';

class LeaderPostesMapPage extends StatefulWidget {
  const LeaderPostesMapPage({super.key});

  @override
  State<LeaderPostesMapPage> createState() => _LeaderPostesMapPageState();
}

class _LeaderPostesMapPageState extends State<LeaderPostesMapPage> {
  final TextEditingController posteController = TextEditingController();

  void ajouterPoste() {
    posteController.clear();
    String selectedZone = AppData.zonesUsine.first;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ajouter un poste'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: posteController,
              decoration: const InputDecoration(
                labelText: 'Nom du poste',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: selectedZone,
              decoration: const InputDecoration(
                labelText: 'Zone',
                border: OutlineInputBorder(),
              ),
              items: AppData.zonesUsine
                  .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                  .toList(),
              onChanged: (v) => selectedZone = v!,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (posteController.text.trim().isEmpty) return;
              setState(() {
                AppData.postesZones.add({
                  'poste': posteController.text.trim(),
                  'zone': selectedZone,
                });
              });
              Navigator.pop(context);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void dupliquerPoste(int index) {
    final copie = Map<String, dynamic>.from(AppData.postesZones[index]);
    copie['poste'] = '${copie['poste']} copie';
    setState(() => AppData.postesZones.insert(index + 1, copie));
  }

  void supprimerPoste(int index) {
    setState(() => AppData.postesZones.removeAt(index));
  }

  Widget postesTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Poste')),
          DataColumn(label: Text('Zone actuelle')),
          DataColumn(label: Text('Modifier zone')),
          DataColumn(label: Text('Dupliquer')),
          DataColumn(label: Text('Supprimer')),
        ],
        rows: List.generate(AppData.postesZones.length, (index) {
          final item = AppData.postesZones[index];

          return DataRow(
            cells: [
              DataCell(Text(item['poste'].toString())),
              DataCell(Text(item['zone'].toString())),
              DataCell(
                DropdownButton<String>(
                  value: item['zone'],
                  items: AppData.zonesUsine
                      .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                      .toList(),
                  onChanged: (v) {
                    setState(() {
                      item['zone'] = v!;
                    });
                  },
                ),
              ),
              DataCell(
                IconButton(
                  icon: const Icon(Icons.copy, color: Colors.blue),
                  onPressed: () => dupliquerPoste(index),
                ),
              ),
              DataCell(
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => supprimerPoste(index),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget zoneMap() {
    return Wrap(
      spacing: 18,
      runSpacing: 18,
      children: AppData.zonesUsine.map((zone) {
        final postes = AppData.postesZones
            .where((item) => item['zone'] == zone)
            .toList();

        return Container(
          width: 310,
          constraints: const BoxConstraints(minHeight: 190),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                zone,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(),
              if (postes.isEmpty)
                const Text('Aucun poste dans cette zone')
              else
                ...postes.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('📍 ${p['poste']}'),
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
    posteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Map des postes'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Map des postes',
              style: TextStyle(
                color: Colors.red,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Placer les postes dans les bonnes zones de l’usine.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: ajouterPoste,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter poste'),
            ),
            const SizedBox(height: 20),
            postesTable(),
            const SizedBox(height: 30),
            zoneMap(),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class AgentMaitriseZonesPage extends StatefulWidget {
  const AgentMaitriseZonesPage({super.key});

  @override
  State<AgentMaitriseZonesPage> createState() =>
      _AgentMaitriseZonesPageState();
}

class _AgentMaitriseZonesPageState
    extends State<AgentMaitriseZonesPage> {
  final TextEditingController zoneController =
      TextEditingController();

  final List<Map<String, dynamic>> zones = [
    {
      'nom': 'Production',
      'atelier': 'Soudure',
    },
    {
      'nom': 'Production',
      'atelier': 'Peinture',
    },
    {
      'nom': 'Maintenance',
      'atelier': 'Maintenance',
    },
  ];

  String atelier = 'Soudure';

  void ajouterZone() {
    if (zoneController.text.trim().isEmpty) return;

    setState(() {
      zones.add({
        'nom': zoneController.text.trim(),
        'atelier': atelier,
      });
    });

    zoneController.clear();
  }

  void supprimerZone(int index) {
    setState(() {
      zones.removeAt(index);
    });
  }

  void modifierZone(int index) {
    final controller = TextEditingController(
      text: zones[index]['nom'],
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Modifier zone'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                zones[index]['nom'] =
                    controller.text.trim();
              });

              Navigator.pop(context);
            },
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  Widget statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 34),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(title),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget zoneTable() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Zone')),
            DataColumn(label: Text('Atelier')),
            DataColumn(label: Text('Actions')),
          ],
          rows: List.generate(
            zones.length,
            (index) {
              return DataRow(
                cells: [
                  DataCell(
                    Text(zones[index]['nom']),
                  ),
                  DataCell(
                    Text(zones[index]['atelier']),
                  ),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          onPressed: () =>
                              modifierZone(index),
                          icon: const Icon(
                            Icons.edit,
                            color: Colors.blue,
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              supprimerZone(index),
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Gestion des Zones',
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Zones de l’usine',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Créer, modifier ou supprimer les zones.',
              style: TextStyle(
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 25),

            Wrap(
              spacing: 15,
              runSpacing: 15,
              children: [
                statCard(
                  'Zones',
                  zones.length.toString(),
                  Icons.location_on,
                  Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 30),

            Container(
              padding:
                  const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(
                        22),
              ),
              child: Column(
                children: [
                  TextField(
                    controller:
                        zoneController,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Nom zone',
                      border:
                          OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(
                      height: 15),

                  DropdownButtonFormField<
                      String>(
                    value: atelier,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Atelier',
                      border:
                          OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Soudure',
                        child:
                            Text('Soudure'),
                      ),
                      DropdownMenuItem(
                        value: 'Peinture',
                        child:
                            Text('Peinture'),
                      ),
                      DropdownMenuItem(
                        value:
                            'Assemblage',
                        child: Text(
                            'Assemblage'),
                      ),
                    ],
                    onChanged: (v) {
                      setState(() {
                        atelier = v!;
                      });
                    },
                  ),

                  const SizedBox(
                      height: 20),

                  SizedBox(
                    width:
                        double.infinity,
                    height: 55,
                    child:
                        ElevatedButton.icon(
                      onPressed:
                          ajouterZone,
                      icon: const Icon(
                          Icons.add),
                      label: const Text(
                          'AJOUTER ZONE'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            zoneTable(),
          ],
        ),
      ),
    );
  }
}
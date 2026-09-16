import 'package:flutter/material.dart';

class SoudurePlanProductionPage extends StatefulWidget {
  const SoudurePlanProductionPage({super.key});

  @override
  State<SoudurePlanProductionPage> createState() =>
      _SoudurePlanProductionPageState();
}

class _SoudurePlanProductionPageState extends State<SoudurePlanProductionPage> {
  final List<String> selectedWidgets = [
    'Production',
    'Effectif',
    'Horaires',
    'Résumé KPI',
  ];

  final List<String> availableWidgets = [
    'Production',
    'Effectif',
    'Ordres production',
    'Horaires',
    'Temps arrêt',
    'Résumé KPI',
    'Actions',
  ];

  String selectedDate = '22/04/2026';
  String selectedLigne = 'Ligne E CDC 316';
  String selectedEquipe = 'Nuit';

  final dates = ['22/04/2026', '23/04/2026', '24/04/2026'];
  final lignes = ['Ligne C CDC 324', 'Ligne E CDC 316', 'Ligne B CDC 316'];
  final equipes = ['Matin', 'Après-midi', 'Nuit'];

  final List<Map<String, String>> ordres = [
    {
      'ordre': 'Ordre 1',
      'reference': 'D08F111000BR-4',
      'vague': '6910',
      'objectif': '54',
      'resultat': '54',
      'statut': 'OK',
      'debut': '21:00',
      'fin': '21:20',
      'duree': '00:20',
    },
    {
      'ordre': 'Ordre 2',
      'reference': 'D08F111000BR-4',
      'vague': '6920',
      'objectif': '46',
      'resultat': '31',
      'statut': 'Écart',
      'debut': '01:34',
      'fin': '04:50',
      'duree': '03:16',
    },
    {
      'ordre': 'Nettoyage',
      'reference': 'NETTOYAGE',
      'vague': '-',
      'objectif': '-',
      'resultat': '-',
      'statut': 'Prévu',
      'debut': '04:50',
      'fin': '05:00',
      'duree': '00:10',
    },
  ];

  final List<Map<String, String>> effectifs = [
    {
      'poste': 'Leader',
      'operateur': 'ALLART Damien',
      'organisation': 'Mission équipe',
      'epi': 'OK',
      'horaire': 'OK',
    },
    {
      'poste': 'Poste 1',
      'operateur': 'MONDOT Quentin',
      'organisation': '-',
      'epi': 'OK',
      'horaire': 'OK',
    },
    {
      'poste': 'Poste 3',
      'operateur': 'BLONDEL Peter',
      'organisation': 'Formation',
      'epi': 'OK',
      'horaire': 'OK',
    },
    {
      'poste': 'Poste 4',
      'operateur': 'LECARPENTIER Gregory',
      'organisation': 'Adaptation poste',
      'epi': 'OK',
      'horaire': 'OK',
    },
  ];

  final List<Map<String, String>> arrets = [
    {'code': '30', 'motif': 'Morning meeting', 'temps': '1,33'},
    {'code': '38', 'motif': 'Nettoyage 5S', 'temps': '0,67'},
    {'code': '31', 'motif': 'Formation', 'temps': '4,00'},
    {'code': '22', 'motif': 'Panne machine', 'temps': '2,67'},
  ];

  int get totalObjectif {
    return ordres
        .map((o) => int.tryParse(o['objectif'] ?? '') ?? 0)
        .fold(0, (a, b) => a + b);
  }

  int get totalResultat {
    return ordres
        .map((o) => int.tryParse(o['resultat'] ?? '') ?? 0)
        .fold(0, (a, b) => a + b);
  }

  double get tauxRealisation {
    if (totalObjectif == 0) return 0;
    return (totalResultat / totalObjectif) * 100;
  }

  double get totalTempsArret {
    return arrets
        .map((a) => double.tryParse((a['temps'] ?? '0').replaceAll(',', '.')) ?? 0)
        .fold(0, (a, b) => a + b);
  }

  void addWidget(String name) {
    if (!selectedWidgets.contains(name)) {
      setState(() => selectedWidgets.add(name));
    }
  }

  void removeWidget(String name) {
    setState(() => selectedWidgets.remove(name));
  }

  Widget miniWidget(String title, IconData icon, Color color) {
    return Draggable<String>(
      data: title,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 180,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(title, style: const TextStyle(color: Colors.white)),
        ),
      ),
      child: InkWell(
        onTap: () => addWidget(title),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color),
          ),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ),
              const Icon(Icons.drag_indicator, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }

  Widget card({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12),
        ],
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
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => removeWidget(title),
                icon: const Icon(Icons.close, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }

  Widget dropdown({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required Function(String) onChanged,
  }) {
    return SizedBox(
      width: 250,
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    );
  }

  Widget productionWidget() {
    return card(
      title: 'Production',
      icon: Icons.factory,
      color: Colors.blue,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          dropdown(
            label: 'Date',
            value: selectedDate,
            items: dates,
            icon: Icons.calendar_month,
            onChanged: (v) => setState(() => selectedDate = v),
          ),
          dropdown(
            label: 'Ligne',
            value: selectedLigne,
            items: lignes,
            icon: Icons.precision_manufacturing,
            onChanged: (v) => setState(() => selectedLigne = v),
          ),
          dropdown(
            label: 'Équipe',
            value: selectedEquipe,
            items: equipes,
            icon: Icons.groups,
            onChanged: (v) => setState(() => selectedEquipe = v),
          ),
        ],
      ),
    );
  }

  Widget effectifWidget() {
    return card(
      title: 'Effectif',
      icon: Icons.people,
      color: Colors.green,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Poste')),
            DataColumn(label: Text('Opérateur')),
            DataColumn(label: Text('Organisation')),
            DataColumn(label: Text('EPI')),
            DataColumn(label: Text('Horaire')),
          ],
          rows: effectifs.map((e) {
            return DataRow(cells: [
              DataCell(Text(e['poste']!)),
              DataCell(Text(e['operateur']!)),
              DataCell(Text(e['organisation']!)),
              DataCell(Text(e['epi']!)),
              DataCell(Text(e['horaire']!)),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget ordresWidget() {
    return card(
      title: 'Ordres production',
      icon: Icons.assignment,
      color: Colors.orange,
      child: Column(
        children: ordres.map((o) {
          final ok = o['statut'] == 'OK';
          return Card(
            color: ok ? Colors.green.withOpacity(0.08) : Colors.red.withOpacity(0.08),
            child: ListTile(
              leading: Icon(ok ? Icons.check_circle : Icons.warning,
                  color: ok ? Colors.green : Colors.red),
              title: Text('${o['ordre']} - ${o['reference']}'),
              subtitle: Text(
                'Vague : ${o['vague']} | Objectif : ${o['objectif']} | Résultat : ${o['resultat']}',
              ),
              trailing: Text(
                o['statut']!,
                style: TextStyle(
                  color: ok ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget horairesWidget() {
    return card(
      title: 'Horaires',
      icon: Icons.access_time,
      color: Colors.teal,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Ordre')),
            DataColumn(label: Text('Référence')),
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('Début')),
            DataColumn(label: Text('Fin')),
            DataColumn(label: Text('Durée')),
          ],
          rows: ordres.map((h) {
            return DataRow(cells: [
              DataCell(Text(h['ordre']!)),
              DataCell(Text(h['reference']!)),
              DataCell(Text(selectedDate)),
              DataCell(Text(h['debut']!)),
              DataCell(Text(h['fin']!)),
              DataCell(Text(h['duree']!)),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget tempsArretWidget() {
    return card(
      title: 'Temps arrêt',
      icon: Icons.timer_off,
      color: Colors.red,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Code')),
            DataColumn(label: Text('Motif')),
            DataColumn(label: Text('Temps')),
          ],
          rows: arrets.map((a) {
            return DataRow(cells: [
              DataCell(Text(a['code']!)),
              DataCell(Text(a['motif']!)),
              DataCell(Text(a['temps']!)),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget resumeKpiWidget() {
    final ecart = totalResultat - totalObjectif;
    final ok = totalResultat >= totalObjectif;

    return card(
      title: 'Résumé KPI',
      icon: Icons.analytics,
      color: Colors.purple,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          kpiBox('Objectif total', '$totalObjectif pièces', Icons.flag, Colors.blue),
          kpiBox('Résultat total', '$totalResultat pièces', Icons.check, Colors.green),
          kpiBox(
            'Écart',
            '${ecart >= 0 ? '+' : ''}$ecart pièces',
            ok ? Icons.check_circle : Icons.warning,
            ok ? Colors.green : Colors.red,
          ),
          kpiBox(
            'Taux réalisation',
            '${tauxRealisation.toStringAsFixed(1)} %',
            Icons.percent,
            tauxRealisation >= 100 ? Colors.green : Colors.orange,
          ),
          kpiBox(
            'Temps arrêt total',
            '${totalTempsArret.toStringAsFixed(2)} h',
            Icons.timer_off,
            Colors.red,
          ),
          kpiBox(
            'Effectif prévu',
            '${effectifs.length} personnes',
            Icons.people,
            Colors.teal,
          ),
        ],
      ),
    );
  }

  Widget kpiBox(String title, String value, IconData icon, Color color) {
    return Container(
      width: 230,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.black54)),
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget actionsWidget() {
    return card(
      title: 'Actions',
      icon: Icons.touch_app,
      color: Colors.deepOrange,
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.delete_outline),
            label: const Text('Déclarer rebut / NC'),
          ),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.timer),
            label: const Text('Temps arrêt'),
          ),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.comment),
            label: const Text('Observation'),
          ),
        ],
      ),
    );
  }

  Widget buildSelectedWidget(String name) {
    switch (name) {
      case 'Production':
        return productionWidget();
      case 'Effectif':
        return effectifWidget();
      case 'Ordres production':
        return ordresWidget();
      case 'Horaires':
        return horairesWidget();
      case 'Temps arrêt':
        return tempsArretWidget();
      case 'Résumé KPI':
        return resumeKpiWidget();
      case 'Actions':
        return actionsWidget();
      default:
        return const SizedBox();
    }
  }

  IconData iconFor(String name) {
    switch (name) {
      case 'Production':
        return Icons.factory;
      case 'Effectif':
        return Icons.people;
      case 'Ordres production':
        return Icons.assignment;
      case 'Horaires':
        return Icons.access_time;
      case 'Temps arrêt':
        return Icons.timer_off;
      case 'Résumé KPI':
        return Icons.analytics;
      case 'Actions':
        return Icons.touch_app;
      default:
        return Icons.widgets;
    }
  }

  Color colorFor(String name) {
    switch (name) {
      case 'Production':
        return Colors.blue;
      case 'Effectif':
        return Colors.green;
      case 'Ordres production':
        return Colors.orange;
      case 'Horaires':
        return Colors.teal;
      case 'Temps arrêt':
        return Colors.red;
      case 'Résumé KPI':
        return Colors.purple;
      case 'Actions':
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }

  void enregistrer() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Plan de production enregistré'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Soudure - Plan de Production'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Row(
        children: [
          Container(
            width: 290,
            height: double.infinity,
            padding: const EdgeInsets.all(18),
            color: Colors.white,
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
                const SizedBox(height: 8),
                const Text(
                  'Clique ou glisse un widget vers la zone centrale.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    children: availableWidgets.map((name) {
                      return miniWidget(name, iconFor(name), colorFor(name));
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: DragTarget<String>(
              onAcceptWithDetails: (details) => addWidget(details.data),
              builder: (context, candidateData, rejectedData) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      const Text(
                        'Plan de Production',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Ajoutez les informations utiles sous forme de widgets.',
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 28),
                      if (selectedWidgets.isEmpty)
                        Container(
                          width: double.infinity,
                          height: 300,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: const Text(
                            'Glissez un widget ici',
                            style: TextStyle(color: Colors.black54, fontSize: 22),
                          ),
                        )
                      else
                        Column(
                          children: selectedWidgets
                              .map((name) => buildSelectedWidget(name))
                              .toList(),
                        ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton.icon(
                          onPressed: enregistrer,
                          icon: const Icon(Icons.save),
                          label: const Text(
                            'ENREGISTRER LE PLAN DE PRODUCTION',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
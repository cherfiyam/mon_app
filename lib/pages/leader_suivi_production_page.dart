import 'package:flutter/material.dart';

class LeaderSuiviProductionPage extends StatefulWidget {
  const LeaderSuiviProductionPage({super.key});

  @override
  State<LeaderSuiviProductionPage> createState() =>
      _LeaderSuiviProductionPageState();
}

class _LeaderSuiviProductionPageState extends State<LeaderSuiviProductionPage> {
  final List<String> selectedWidgets = [
    'Production actuelle',
    'Objectif',
    'Avancement',
  ];

  final List<String> availableWidgets = [
    'Production actuelle',
    'Objectif',
    'Avancement',
    'Temps arrêt',
    'Incident en cours',
    'Anomalies',
    'Qualité',
    'Sécurité',
    'Main d’œuvre',
    'KPI',
  ];

  void addWidget(String name) {
    if (!selectedWidgets.contains(name)) {
      setState(() {
        selectedWidgets.add(name);
      });
    }
  }

  void removeWidget(String name) {
    setState(() {
      selectedWidgets.remove(name);
    });
  }

  Color colorFor(String name) {
    switch (name) {
      case 'Production actuelle':
        return Colors.blue;
      case 'Objectif':
        return Colors.green;
      case 'Avancement':
        return Colors.orange;
      case 'Temps arrêt':
        return Colors.red;
      case 'Incident en cours':
        return Colors.deepOrange;
      case 'Anomalies':
        return Colors.purple;
      case 'Qualité':
        return Colors.teal;
      case 'Sécurité':
        return Colors.indigo;
      case 'Main d’œuvre':
        return Colors.brown;
      case 'KPI':
        return Colors.deepPurple;
      default:
        return Colors.grey;
    }
  }

  IconData iconFor(String name) {
    switch (name) {
      case 'Production actuelle':
        return Icons.precision_manufacturing;
      case 'Objectif':
        return Icons.flag;
      case 'Avancement':
        return Icons.trending_up;
      case 'Temps arrêt':
        return Icons.timer_off;
      case 'Incident en cours':
        return Icons.warning_amber_rounded;
      case 'Anomalies':
        return Icons.report_problem;
      case 'Qualité':
        return Icons.verified;
      case 'Sécurité':
        return Icons.health_and_safety;
      case 'Main d’œuvre':
        return Icons.groups;
      case 'KPI':
        return Icons.bar_chart;
      default:
        return Icons.widgets;
    }
  }

  Widget miniWidget(String name) {
    final color = colorFor(name);

    return Draggable<String>(
      data: name,
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          width: 230,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(iconFor(name), color: Colors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.4,
        child: miniWidgetContent(name),
      ),
      child: InkWell(
        onTap: () => addWidget(name),
        child: miniWidgetContent(name),
      ),
    );
  }

  Widget miniWidgetContent(String name) {
    final color = colorFor(name);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(iconFor(name), color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Icon(Icons.drag_indicator, color: Colors.black38),
        ],
      ),
    );
  }

  Widget suiviWidget(String name) {
    final color = colorFor(name);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(iconFor(name), color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => removeWidget(name),
                icon: const Icon(Icons.close, color: Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 16),
          contentFor(name),
        ],
      ),
    );
  }

  Widget contentFor(String name) {
    switch (name) {
      case 'Production actuelle':
        return infoTable([
          ['Ligne', 'Soudure - Ligne C'],
          ['Référence', 'Réf. Yamaha'],
          ['Réalisé', '312 pièces'],
          ['Reste à produire', '208 pièces'],
        ]);

      case 'Objectif':
        return infoTable([
          ['Objectif jour', '520 pièces'],
          ['Objectif heure', '65 pièces / heure'],
          ['Objectif qualité', '0 défaut critique'],
        ]);

      case 'Avancement':
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            kpiSmall('Avancement', '60 %', Icons.trending_up, Colors.orange),
            kpiSmall('Réalisé', '312', Icons.check_circle, Colors.green),
            kpiSmall('Reste', '208', Icons.pending, Colors.blue),
          ],
        );

      case 'Temps arrêt':
        return infoTable([
          ['Temps arrêt total', '25 min'],
          ['Dernier arrêt', 'Robot C4'],
          ['Début arrêt', '09:15'],
          ['Fin arrêt', '09:40'],
        ]);

      case 'Incident en cours':
        return infoTable([
          ['Type incident', 'Robot'],
          ['Poste', 'C4'],
          ['Statut', 'En cours'],
          ['Pilote', 'Technicien'],
        ]);

      case 'Anomalies':
        return infoTable([
          ['Anomalies ouvertes', '2'],
          ['Anomalie 1', 'Fuite air poste C4'],
          ['Anomalie 2', 'EPI manquant'],
          ['Statut', 'À suivre'],
        ]);

      case 'Qualité':
        return infoTable([
          ['Pièces conformes', '306'],
          ['Pièces NC', '6'],
          ['Taux qualité', '98 %'],
          ['Point vigilance', 'Aspect soudure'],
        ]);

      case 'Sécurité':
        return infoTable([
          ['Accident', '0'],
          ['Presque accident', '0'],
          ['EPI NC', '1'],
          ['Action', 'Rappel EPI'],
        ]);

      case 'Main d’œuvre':
        return infoTable([
          ['Effectif prévu', '12'],
          ['Présents', '11'],
          ['Absents', '1'],
          ['Polyvalent', '1'],
        ]);

      case 'KPI':
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            kpiSmall('Production', '60 %', Icons.bar_chart, Colors.blue),
            kpiSmall('Qualité', '98 %', Icons.verified, Colors.green),
            kpiSmall('Sécurité', '0', Icons.health_and_safety, Colors.red),
            kpiSmall('Arrêt', '25 min', Icons.timer_off, Colors.orange),
          ],
        );

      default:
        return const Text('Information non disponible.');
    }
  }

  Widget infoTable(List<List<String>> rows) {
    return Column(
      children: rows.map((row) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F6F8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  row[0],
                  style: const TextStyle(
                    color: Colors.black54,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  row[1],
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget kpiSmall(String title, String value, IconData icon, Color color) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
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

  void enregistrerSuivi() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Suivi production enregistré'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Leader - Suivi Production'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Row(
        children: [
          Container(
            width: 310,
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
                  'Clique ou glisse les indicateurs dans le suivi production.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    children: availableWidgets.map((name) {
                      return miniWidget(name);
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: DragTarget<String>(
              onAcceptWithDetails: (details) {
                addWidget(details.data);
              },
              builder: (context, candidateData, rejectedData) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      const Text(
                        'Suivi Production',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Suivi en temps réel de la production, des arrêts, des anomalies et des KPI.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                      const SizedBox(height: 28),
                      if (selectedWidgets.isEmpty)
                        Container(
                          height: 320,
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: const Text(
                            'Glissez les indicateurs ici',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 22,
                            ),
                          ),
                        )
                      else
                        Column(
                          children: selectedWidgets
                              .map((name) => suiviWidget(name))
                              .toList(),
                        ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton.icon(
                          onPressed: enregistrerSuivi,
                          icon: const Icon(Icons.save),
                          label: const Text(
                            'ENREGISTRER LE SUIVI PRODUCTION',
                            style: TextStyle(
                              fontSize: 18,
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
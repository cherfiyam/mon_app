import 'dart:async';
import 'package:flutter/material.dart';
import '../app_data.dart';

class LeaderIncidentsPage extends StatefulWidget {
  const LeaderIncidentsPage({super.key});

  @override
  State<LeaderIncidentsPage> createState() => _LeaderIncidentsPageState();
}

class _LeaderIncidentsPageState extends State<LeaderIncidentsPage> {
  final TextEditingController descriptionController = TextEditingController();

  Timer? timer;
  DateTime? startTime;
  Duration elapsed = Duration.zero;
  bool isRunning = false;

  String formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void startIncident() {
    if (descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir le message de l’incident'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      startTime = DateTime.now();
      elapsed = Duration.zero;
      isRunning = true;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && startTime != null) {
        setState(() {
          elapsed = DateTime.now().difference(startTime!);
        });
      }
    });
  }

  void stopIncident() {
    timer?.cancel();

    final now = DateTime.now();

    AppData.incidents.add({
      'description': descriptionController.text.trim(),
      'debut': startTime,
      'fin': now,
      'duree': formatDuration(elapsed),
      'statut': 'Résolu',
    });

    setState(() {
      isRunning = false;
      startTime = null;
      elapsed = Duration.zero;
      descriptionController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Incident arrêté et enregistré'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget incidentBox() {
    return Container(
      width: 520,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Colors.red,
            size: 70,
          ),
          const SizedBox(height: 18),
          const Text(
            'Déclaration incident',
            style: TextStyle(
              color: Colors.red,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: descriptionController,
            enabled: !isRunning,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Exemple : Machine assemblage arrêtée...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 26),
          Text(
            formatDuration(elapsed),
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: isRunning ? Colors.red : Colors.black,
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: isRunning ? stopIncident : startIncident,
              icon: Icon(isRunning ? Icons.stop : Icons.play_arrow),
              label: Text(
                isRunning ? 'STOP INCIDENT' : 'START INCIDENT',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isRunning ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget historiqueBox() {
    return Container(
      width: 720,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Historique incidents',
            style: TextStyle(
              color: Colors.red,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          AppData.incidents.isEmpty
              ? const Text(
                  'Aucun incident enregistré.',
                  style: TextStyle(color: Colors.black54),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      Colors.red.withOpacity(0.10),
                    ),
                    columns: const [
                      DataColumn(label: Text('Message')),
                      DataColumn(label: Text('Durée')),
                      DataColumn(label: Text('Statut')),
                    ],
                    rows: AppData.incidents.map((incident) {
                      return DataRow(
                        cells: [
                          DataCell(Text(incident['description'].toString())),
                          DataCell(Text(incident['duree'].toString())),
                          DataCell(
                            Text(
                              incident['statut'].toString(),
                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Gestion des incidents'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Wrap(
          spacing: 26,
          runSpacing: 26,
          children: [
            incidentBox(),
            historiqueBox(),
          ],
        ),
      ),
    );
  }
}
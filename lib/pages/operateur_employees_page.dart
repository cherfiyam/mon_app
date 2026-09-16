import 'dart:async';
import 'package:flutter/material.dart';
import '../app_data.dart';
import 'operateur_dashboard_page.dart';

class OperateurEmployeesPage extends StatefulWidget {
  const OperateurEmployeesPage({super.key});

  @override
  State<OperateurEmployeesPage> createState() => _OperateurEmployeesPageState();
}

class _OperateurEmployeesPageState extends State<OperateurEmployeesPage> {
  final TextEditingController anomalieController = TextEditingController();

  String? selectedOperateur;
  String? selectedPoste;
  String? selectedZone;

  Timer? timer;
  DateTime? startTime;
  Duration duration = Duration.zero;
  bool isRunning = false;

  String formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void startAnomalie() {
    if (selectedOperateur == null ||
        selectedPoste == null ||
        selectedZone == null ||
        anomalieController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir toutes les informations'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      startTime = DateTime.now();
      duration = Duration.zero;
      isRunning = true;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && startTime != null) {
        setState(() {
          duration = DateTime.now().difference(startTime!);
        });
      }
    });
  }

  void stopAnomalie() {
    timer?.cancel();
    final now = DateTime.now();

    AppData.anomalies.add({
      'anomalie': anomalieController.text.trim(),
      'operateur': selectedOperateur,
      'poste': selectedPoste,
      'zone': selectedZone,
      'date': '${now.day}/${now.month}/${now.year}',
      'heure': '${now.hour}:${now.minute.toString().padLeft(2, '0')}',
      'duree': formatDuration(duration),
      'solution': 'À traiter',
      'commentaire': 'Déclarée depuis espace opérateur',
      'status': 'Résolue',
      'createdAt': startTime ?? now,
    });

    setState(() {
      isRunning = false;
      startTime = null;
      duration = Duration.zero;
      selectedOperateur = null;
      selectedPoste = null;
      selectedZone = null;
      anomalieController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Anomalie enregistrée avec succès'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget anomalieBox() {
    final postes = AppData.operateurs
        .map((op) => op['poste'].toString())
        .toSet()
        .toList();

    final zones = AppData.operateurs
        .map((op) => op['zone'].toString())
        .toSet()
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 32),
              SizedBox(width: 10),
              Text(
                'Déclaration anomalie',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Wrap(
            spacing: 18,
            runSpacing: 18,
            children: [
              SizedBox(
                width: 280,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedOperateur,
                  decoration: const InputDecoration(
                    labelText: 'Opérateur',
                    border: OutlineInputBorder(),
                  ),
                  items: AppData.operateurs.map((op) {
                    return DropdownMenuItem<String>(
                      value: op['nom'].toString(),
                      child: Text(op['nom'].toString()),
                    );
                  }).toList(),
                  onChanged: isRunning
                      ? null
                      : (value) {
                          setState(() {
                            selectedOperateur = value;
                            final op = AppData.operateurs.firstWhere(
                              (element) => element['nom'] == value,
                            );
                            selectedPoste = op['poste'].toString();
                            selectedZone = op['zone'].toString();
                          });
                        },
                ),
              ),

              SizedBox(
                width: 280,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedPoste,
                  decoration: const InputDecoration(
                    labelText: 'Poste',
                    border: OutlineInputBorder(),
                  ),
                  items: postes.map((poste) {
                    return DropdownMenuItem<String>(
                      value: poste,
                      child: Text(poste),
                    );
                  }).toList(),
                  onChanged: isRunning
                      ? null
                      : (value) {
                          setState(() {
                            selectedPoste = value;
                          });
                        },
                ),
              ),

              SizedBox(
                width: 280,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedZone,
                  decoration: const InputDecoration(
                    labelText: 'Zone',
                    border: OutlineInputBorder(),
                  ),
                  items: zones.map((zone) {
                    return DropdownMenuItem<String>(
                      value: zone,
                      child: Text(zone),
                    );
                  }).toList(),
                  onChanged: isRunning
                      ? null
                      : (value) {
                          setState(() {
                            selectedZone = value;
                          });
                        },
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          TextField(
            controller: anomalieController,
            enabled: !isRunning,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description anomalie',
              hintText: 'Exemple : machine arrêtée, pièce manquante...',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              const Icon(Icons.timer, color: Colors.red, size: 34),
              const SizedBox(width: 12),
              Text(
                formatDuration(duration),
                style: TextStyle(
                  color: isRunning ? Colors.red : Colors.black,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isRunning ? stopAnomalie : startAnomalie,
                  icon: Icon(isRunning ? Icons.stop : Icons.play_arrow),
                  label: Text(
                    isRunning ? 'STOP' : 'START',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isRunning ? Colors.red : Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 34),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget employeeBox(Map<String, dynamic> employee) {
    final String name = employee['nom'];
    final String zone = employee['zone'];
    final String poste = employee['poste'];
    final String statut = employee['statut'];

    final bool isDone = AppData.checklistDone[name] == true;
    final String mood = AppData.moods[name] ?? 'Non renseigné';

    return Container(
      width: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDone ? Colors.green.withOpacity(0.12) : const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDone ? Colors.green : Colors.black12,
          width: isDone ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 45,
            backgroundColor: isDone ? Colors.green : Colors.black,
            child: Icon(
              isDone ? Icons.check_circle : Icons.badge,
              color: Colors.white,
              size: 45,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: isDone ? Colors.green : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            zone,
            style: const TextStyle(fontSize: 15, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          Text(
            poste,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 8),
          Text(
            statut,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: statut == 'Actif' ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Mood : $mood',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: mood == 'Non renseigné' ? Colors.orange : Colors.green,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 135,
            height: 45,
            child: ElevatedButton(
              onPressed: isDone
                  ? null
                  : () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OperateurDashboardPage(
                            employeeName: name,
                          ),
                        ),
                      );
                      setState(() {});
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.green,
                disabledForegroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                isDone ? 'Validée' : 'Entrer',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (isDone) ...[
            const SizedBox(height: 12),
            const Text(
              'Non modifiable',
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    anomalieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Espace opérateur'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Liste des opérateurs',
              style: TextStyle(
                color: Colors.red,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'L’opérateur peut remplir sa checklist puis déclarer une anomalie si nécessaire.',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 26),

            Wrap(
              spacing: 22,
              runSpacing: 22,
              children: AppData.operateurs.map(employeeBox).toList(),
            ),

            const SizedBox(height: 30),

            anomalieBox(),
          ],
        ),
      ),
    );
  }
}
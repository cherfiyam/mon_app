import 'dart:io';
import 'package:flutter/material.dart';
import '../app_data.dart';
import '../services/rapport_export_service.dart';

class ManagerReportsPage extends StatefulWidget {
  const ManagerReportsPage({super.key});

  @override
  State<ManagerReportsPage> createState() => _ManagerReportsPageState();
}

class _ManagerReportsPageState extends State<ManagerReportsPage> {
  bool exportEnCours = false;
  String recherche = '';

  List<Map<String, dynamic>> get rapportsFiltres {
    final texte = recherche.trim().toLowerCase();
    final liste = AppData.managerReports.reversed.toList();
    if (texte.isEmpty) return liste;
    return liste.where((r) {
      return r.values.any(
        (v) => v.toString().toLowerCase().contains(texte),
      );
    }).toList();
  }

  num nombre(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value.toString().replaceAll(',', '.')) ?? 0;
  }

  Widget infoBox({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: 225,
      height: 90,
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
    );
  }

  Future<void> exporter(Future<File> Function() action) async {
    if (exportEnCours) return;
    setState(() => exportEnCours = true);
    try {
      final file = await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fichier créé : ${file.path}'),
          backgroundColor: Colors.green,
        ),
      );
      await RapportExportService.partager(file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur export : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => exportEnCours = false);
    }
  }

  Widget reportCard(Map<String, dynamic> report, int index) {
    final leader = (report['leader'] ?? 'Non renseigné').toString();
    final zone = (report['zone'] ?? '').toString();
    final shift = (report['shift'] ?? '').toString();
    final date = (report['date'] ?? '').toString();
    final heure = (report['heure'] ?? '').toString();
    final objectif = nombre(report['objectif']);
    final production = nombre(report['production']);
    final quantite = nombre(report['quantite']);
    final qualite = nombre(report['qualite']);
    final defauts = nombre(report['nombreDefautsOuverts']);

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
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
            'Rapport ${index + 1} — $date',
            style: const TextStyle(
              color: Colors.red,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              infoBox(title: 'Leader', value: leader, icon: Icons.person, color: Colors.red),
              infoBox(title: 'Zone', value: zone, icon: Icons.factory, color: Colors.blueGrey),
              infoBox(title: 'Équipe', value: shift, icon: Icons.schedule, color: Colors.orange),
              infoBox(title: 'Date / Heure', value: '$date - $heure', icon: Icons.calendar_today, color: Colors.green),
              infoBox(title: 'Objectif', value: '$objectif', icon: Icons.flag, color: Colors.indigo),
              infoBox(title: 'Production', value: '$production', icon: Icons.factory_outlined, color: Colors.blue),
              infoBox(title: 'Quantité conforme', value: '$quantite', icon: Icons.inventory, color: Colors.orange),
              infoBox(title: 'Qualité', value: '$qualite %', icon: Icons.verified, color: Colors.green),
              infoBox(title: 'Défauts ouverts', value: '$defauts', icon: Icons.warning_amber, color: defauts > 0 ? Colors.red : Colors.green),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Commentaire Agent : ${(report['commentaireAgent'] ?? '').toString().isEmpty ? 'Aucun' : report['commentaireAgent']}'),
                const SizedBox(height: 8),
                Text('Commentaire Leader : ${(report['commentaireLeader'] ?? '').toString().isEmpty ? 'Aucun' : report['commentaireLeader']}'),
                if ((report['document'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Document : ${report['document']}'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reports = rapportsFiltres;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Rapports Manager'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rapports de production',
              style: TextStyle(
                color: Colors.red,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Rapports validés par les Leaders et exports Excel / CSV réels.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: 350,
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Rechercher',
                      hintText: 'Leader, zone, date...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => recherche = v),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: exportEnCours
                      ? null
                      : () => exporter(RapportExportService.creerExcel),
                  icon: const Icon(Icons.table_view),
                  label: const Text('EXPORTER EXCEL'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: exportEnCours
                      ? null
                      : () => exporter(RapportExportService.creerCsv),
                  icon: const Icon(Icons.description),
                  label: const Text('EXPORTER CSV'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
                  ),
                ),
                if (exportEnCours)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            if (reports.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.black12),
                ),
                child: const Center(
                  child: Text(
                    'Aucun rapport disponible pour le moment.',
                    style: TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                ),
              )
            else
              ...List.generate(
                reports.length,
                (index) => reportCard(reports[index], index),
              ),
          ],
        ),
      ),
    );
  }
}

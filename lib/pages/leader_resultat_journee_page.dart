import 'package:flutter/material.dart';

class LeaderResultatJourneePage extends StatefulWidget {
  const LeaderResultatJourneePage({super.key});

  @override
  State<LeaderResultatJourneePage> createState() =>
      _LeaderResultatJourneePageState();
}

class _LeaderResultatJourneePageState extends State<LeaderResultatJourneePage> {
  final TextEditingController objectifController =
      TextEditingController(text: '520');
  final TextEditingController realiseController =
      TextEditingController(text: '510');
  final TextEditingController tempsArretController =
      TextEditingController(text: '25');
  final TextEditingController anomaliesController =
      TextEditingController(text: '2');
  final TextEditingController commentaireController = TextEditingController();

  double get taux {
    final objectif = double.tryParse(objectifController.text) ?? 0;
    final realise = double.tryParse(realiseController.text) ?? 0;
    if (objectif == 0) return 0;
    return (realise / objectif) * 100;
  }

  Widget fieldBox({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return SizedBox(
      width: maxLines == 1 ? 260 : double.infinity,
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: maxLines == 1 ? TextInputType.number : TextInputType.text,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget kpiCard(String title, String value, IconData icon, Color color) {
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
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.black54)),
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

  void enregistrer() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Résultat journée enregistré'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    objectifController.dispose();
    realiseController.dispose();
    tempsArretController.dispose();
    anomaliesController.dispose();
    commentaireController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tauxTexte = '${taux.toStringAsFixed(1)} %';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Leader - Résultat Journée'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Résultat Journée',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bilan de fin de poste : production réalisée, taux d’atteinte, temps d’arrêt, anomalies et commentaires.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),

            const SizedBox(height: 28),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                kpiCard(
                  'Objectif',
                  objectifController.text,
                  Icons.flag,
                  Colors.blue,
                ),
                kpiCard(
                  'Réalisé',
                  realiseController.text,
                  Icons.check_circle,
                  Colors.green,
                ),
                kpiCard(
                  'Taux',
                  tauxTexte,
                  Icons.percent,
                  taux >= 100 ? Colors.green : Colors.orange,
                ),
                kpiCard(
                  'Temps arrêt',
                  '${tempsArretController.text} min',
                  Icons.timer_off,
                  Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 28),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.green, width: 2),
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
                  const Text(
                    'Saisie du bilan',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 22),

                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      fieldBox(
                        label: 'Objectif production',
                        icon: Icons.flag,
                        controller: objectifController,
                      ),
                      fieldBox(
                        label: 'Production réalisée',
                        icon: Icons.check_circle,
                        controller: realiseController,
                      ),
                      fieldBox(
                        label: 'Temps arrêt total',
                        icon: Icons.timer_off,
                        controller: tempsArretController,
                      ),
                      fieldBox(
                        label: 'Nombre anomalies',
                        icon: Icons.warning,
                        controller: anomaliesController,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  fieldBox(
                    label: 'Commentaire fin de poste',
                    icon: Icons.comment,
                    controller: commentaireController,
                    maxLines: 4,
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: enregistrer,
                      icon: const Icon(Icons.save),
                      label: const Text(
                        'ENREGISTRER LE RÉSULTAT JOURNÉE',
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
            ),
          ],
        ),
      ),
    );
  }
}
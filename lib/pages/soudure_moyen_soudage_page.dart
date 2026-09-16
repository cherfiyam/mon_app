import 'package:flutter/material.dart';

class SoudureMoyenSoudagePage extends StatefulWidget {
  const SoudureMoyenSoudagePage({super.key});

  @override
  State<SoudureMoyenSoudagePage> createState() =>
      _SoudureMoyenSoudagePageState();
}

class _SoudureMoyenSoudagePageState extends State<SoudureMoyenSoudagePage> {
  final Map<String, bool> checked = {};
  String? problemeRecent;
  bool photoDisponible = false;

  final TextEditingController commentaireController = TextEditingController();

  final List<String> controles = [
    'Contrôler le moyen de soudage',
    'Vérifier le gabarit',
    'Vérifier les fuites d’air',
    'Contrôler la commande bimanuelle',
    'Vérifier le cycle de bridage',
    'Contrôler l’aspect soudure',
    'Vérifier l’état des câbles',
    'Vérifier la pince de soudage',
  ];

  final List<String> problemesRecents = [
    'Aucun problème',
    'Soudure non conforme',
    'Aspect soudure NC',
    'Fuite d’air du gabarit',
    'Commande bimanuelle HS',
    'Cycle bridage incorrect',
    'Gabarit endommagé',
    'Pince de soudage usée',
    'Câble détérioré',
    'Autre',
  ];

  int get controlesValides => checked.values.where((v) => v == true).length;

  Widget kpiBox(String title, String value, IconData icon, Color color) {
    return Container(
      width: 210,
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
        content: Text('Checklist Moyen de Soudage enregistrée'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    commentaireController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progression =
        ((controlesValides / controles.length) * 100).toStringAsFixed(0);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Soudure - Moyen de Soudage'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Text(
              'Moyen de Soudage',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.red,
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Checklist de contrôle des moyens de soudage : gabarit, fuite d’air, commande bimanuelle, bridage et aspect soudure.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 28),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                kpiBox(
                  'Contrôles',
                  '$controlesValides / ${controles.length}',
                  Icons.checklist,
                  Colors.blue,
                ),
                kpiBox(
                  'Progression',
                  '$progression %',
                  Icons.percent,
                  Colors.green,
                ),
                kpiBox(
                  'Photo',
                  photoDisponible ? 'Oui' : 'Non',
                  Icons.camera_alt,
                  Colors.orange,
                ),
              ],
            ),

            const SizedBox(height: 28),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.red, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Column(
                    children: controles.map((controle) {
                      return CheckboxListTile(
                        value: checked[controle] ?? false,
                        onChanged: (value) {
                          setState(() {
                            checked[controle] = value ?? false;
                          });
                        },
                        title: Text(
                          controle,
                          style: const TextStyle(fontSize: 16),
                        ),
                        secondary:
                            const Icon(Icons.precision_manufacturing),
                        controlAffinity: ListTileControlAffinity.leading,
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 18),

                  DropdownButtonFormField<String>(
                    value: problemeRecent,
                    decoration: const InputDecoration(
                      labelText: 'Commentaire - problème récent',
                      prefixIcon: Icon(Icons.report_problem),
                      border: OutlineInputBorder(),
                    ),
                    items: problemesRecents.map((problem) {
                      return DropdownMenuItem(
                        value: problem,
                        child: Text(problem),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        problemeRecent = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: commentaireController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Commentaire libre',
                      hintText: 'Ajouter une précision si nécessaire...',
                      prefixIcon: Icon(Icons.comment),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        photoDisponible = true;
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Photo ajoutée'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    icon: Icon(
                      photoDisponible ? Icons.check_circle : Icons.camera_alt,
                      color: photoDisponible ? Colors.green : null,
                    ),
                    label: Text(
                      photoDisponible ? 'Photo disponible' : 'Ajouter une photo',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: enregistrer,
                icon: const Icon(Icons.save),
                label: const Text(
                  'ENREGISTRER MOYEN DE SOUDAGE',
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
      ),
    );
  }
}
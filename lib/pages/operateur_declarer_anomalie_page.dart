import 'package:flutter/material.dart';
import '../app_data.dart';

class OperateurDeclarerAnomaliePage extends StatefulWidget {
  final String employeeName;

  const OperateurDeclarerAnomaliePage({
    super.key,
    required this.employeeName,
  });

  @override
  State<OperateurDeclarerAnomaliePage> createState() =>
      _OperateurDeclarerAnomaliePageState();
}

class _OperateurDeclarerAnomaliePageState
    extends State<OperateurDeclarerAnomaliePage> {
  final TextEditingController dateController = TextEditingController();
  final TextEditingController ligneController = TextEditingController();
  final TextEditingController modeleController = TextEditingController();
  final TextEditingController posteController = TextEditingController();
  final TextEditingController problemeController = TextEditingController();
  final TextEditingController commentaireController = TextEditingController();
  final TextEditingController actionController = TextEditingController();

  String priorite = 'Moyenne';
  String statut = 'Ouvert';

  @override
  void initState() {
    super.initState();
    dateController.text = 'Aujourd’hui';
  }

  void enregistrerAnomalie() {
    if (ligneController.text.trim().isEmpty ||
        posteController.text.trim().isEmpty ||
        problemeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir ligne, poste et problème'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    AppData.anomaliesProduction.add({
      'date': dateController.text.trim(),
      'ligne': ligneController.text.trim(),
      'modele': modeleController.text.trim(),
      'poste': posteController.text.trim(),
      'probleme': problemeController.text.trim(),
      'commentaire': commentaireController.text.trim(),
      'action': actionController.text.trim(),
      'priorite': priorite,
      'statut': statut,
      'declarePar': widget.employeeName,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Anomalie envoyée au Leader'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  Widget inputField(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  void dispose() {
    dateController.dispose();
    ligneController.dispose();
    modeleController.dispose();
    posteController.dispose();
    problemeController.dispose();
    commentaireController.dispose();
    actionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Opérateur - Déclarer anomalie'),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Déclarer une anomalie',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Déclaration faite par : ${widget.employeeName}',
              style: const TextStyle(color: Colors.black54, fontSize: 16),
            ),
            const SizedBox(height: 28),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: Column(
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: 280,
                        child: inputField('Date', dateController, Icons.date_range),
                      ),
                      SizedBox(
                        width: 280,
                        child: inputField('Ligne', ligneController, Icons.factory),
                      ),
                      SizedBox(
                        width: 280,
                        child: inputField('Modèle', modeleController, Icons.category),
                      ),
                      SizedBox(
                        width: 280,
                        child: inputField(
                          'Poste',
                          posteController,
                          Icons.precision_manufacturing,
                        ),
                      ),
                      SizedBox(
                        width: 280,
                        child: inputField('Problème', problemeController, Icons.warning),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  inputField(
                    'Commentaire',
                    commentaireController,
                    Icons.comment,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 16),

                  inputField(
                    'Action à faire',
                    actionController,
                    Icons.build,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: priorite,
                    decoration: const InputDecoration(
                      labelText: 'Priorité',
                      prefixIcon: Icon(Icons.priority_high),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Urgent', child: Text('Urgent')),
                      DropdownMenuItem(value: 'Moyenne', child: Text('Moyenne')),
                      DropdownMenuItem(value: 'Faible', child: Text('Faible')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        priorite = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: statut,
                    decoration: const InputDecoration(
                      labelText: 'Statut',
                      prefixIcon: Icon(Icons.task_alt),
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Ouvert', child: Text('Ouvert')),
                      DropdownMenuItem(value: 'En cours', child: Text('En cours')),
                      DropdownMenuItem(value: 'Clôturé', child: Text('Clôturé')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        statut = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton.icon(
                      onPressed: enregistrerAnomalie,
                      icon: const Icon(Icons.send),
                      label: const Text(
                        'ENVOYER AU LEADER',
                        style: TextStyle(fontWeight: FontWeight.bold),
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
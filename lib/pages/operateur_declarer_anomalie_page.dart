import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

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

  final ImagePicker _picker = ImagePicker();

  String priorite = 'Moyenne';
  String statut = 'Ouvert';

  File? _photoAnomalie;

  @override
  void initState() {
    super.initState();
    dateController.text = 'Aujourd’hui';
  }

  // ---------------------------------------------------------------------------
  // PHOTO
  // ---------------------------------------------------------------------------

  Future<void> _choisirPhotoGalerie() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (image == null) return;

      setState(() {
        _photoAnomalie = File(image.path);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible de sélectionner la photo : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _prendrePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1600,
      );

      if (image == null) return;

      setState(() {
        _photoAnomalie = File(image.path);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible de prendre la photo : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _supprimerPhoto() {
    setState(() {
      _photoAnomalie = null;
    });
  }

  // ---------------------------------------------------------------------------
  // ENREGISTREMENT
  // ---------------------------------------------------------------------------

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

    final maintenant = DateTime.now();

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

      // Photo de l'anomalie.
      // Le Leader pourra utiliser ce chemin pour afficher la photo.
      'photo': _photoAnomalie?.path ?? '',

      // Début du compteur.
      'dateDebut': maintenant.toIso8601String(),

      // Ces deux champs seront remplis lors de la clôture.
      'dateCloture': null,
      'tempsResolutionSecondes': null,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Anomalie envoyée au Leader'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  // ---------------------------------------------------------------------------
  // CHAMP
  // ---------------------------------------------------------------------------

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

  // ---------------------------------------------------------------------------
  // SECTION PHOTO
  // ---------------------------------------------------------------------------

  Widget _photoSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.photo_camera,
                color: Colors.red,
              ),
              SizedBox(width: 8),
              Text(
                'Photo de l’anomalie',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _choisirPhotoGalerie,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galerie'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _prendrePhoto,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Caméra'),
                ),
              ),
            ],
          ),
          if (_photoAnomalie != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                _photoAnomalie!,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: _supprimerPhoto,
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                label: const Text(
                  'Supprimer la photo',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ),
          ],
        ],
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

  // ---------------------------------------------------------------------------
  // INTERFACE
  // ---------------------------------------------------------------------------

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
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.red,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: 280,
                        child: inputField(
                          'Date',
                          dateController,
                          Icons.date_range,
                        ),
                      ),
                      SizedBox(
                        width: 280,
                        child: inputField(
                          'Ligne',
                          ligneController,
                          Icons.factory,
                        ),
                      ),
                      SizedBox(
                        width: 280,
                        child: inputField(
                          'Modèle',
                          modeleController,
                          Icons.category,
                        ),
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
                        child: inputField(
                          'Problème',
                          problemeController,
                          Icons.warning,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // PHOTO
                  _photoSection(),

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
                      DropdownMenuItem(
                        value: 'Urgent',
                        child: Text('Urgent'),
                      ),
                      DropdownMenuItem(
                        value: 'Moyenne',
                        child: Text('Moyenne'),
                      ),
                      DropdownMenuItem(
                        value: 'Faible',
                        child: Text('Faible'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        priorite = value;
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
                      DropdownMenuItem(
                        value: 'Ouvert',
                        child: Text('Ouvert'),
                      ),
                      DropdownMenuItem(
                        value: 'En cours',
                        child: Text('En cours'),
                      ),
                      DropdownMenuItem(
                        value: 'Clôturé',
                        child: Text('Clôturé'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        statut = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // INFORMATION COMPTEUR
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.25),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.timer,
                          color: Colors.red,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Le compteur de résolution démarre automatiquement lorsque l’anomalie est envoyée au Leader.',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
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
                        style: TextStyle(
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

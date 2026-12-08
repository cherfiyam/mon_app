import 'package:flutter/material.dart';
import '../api_service.dart';
import '../widgets/poste_peinture_liaison_card.dart';

class FormulaireZoneScreen extends StatefulWidget {
  final String token; // Token de connexion de l'agent de maîtrise

  const FormulaireZoneScreen({Key? key, required this.token}) : super(key: key);

  @override
  State<FormulaireZoneScreen> createState() => _FormulaireZoneScreenState();
}

class _FormulaireZoneScreenState extends State<FormulaireZoneScreen> {
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs pour récupérer les textes saisis
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _responsableController = TextEditingController();
  String _statutSelectionne = 'Actif';
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    _nomController.dispose();
    _descriptionController.dispose();
    _responsableController.dispose();
    super.dispose();
  }

  void _soumettreFormulaire() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      print("--- CLIC SUR ENREGISTRER DÉTECTÉ ---");

      bool succes = await ApiService.creerZone(
        code: _codeController.text,
        nom: _nomController.text,
        description: _descriptionController.text,
        responsable: _responsableController.text,
        statut: _statutSelectionne,
        token: widget.token,
      );

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });

      if (succes) {
        print("✅ Zone enregistrée avec succès !");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Zone créée avec succès !')),
        );
        Navigator.pop(context); // Ferme la modale ou l'écran
      } else {
        print("❌ Échec de l'enregistrement de la zone.");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l’enregistrement.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer une Zone / Atelier'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _codeController,
                decoration:
                    const InputDecoration(labelText: 'Code (optionnel)'),
              ),
              TextFormField(
                controller: _nomController,
                decoration:
                    const InputDecoration(labelText: 'Nom de la zone *'),
                validator: (value) => value == null || value.isEmpty
                    ? 'Veuillez entrer un nom'
                    : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextFormField(
                controller: _responsableController,
                decoration: const InputDecoration(labelText: 'Responsable'),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _statutSelectionne,
                items: ['Actif', 'Inactif'].map((String statut) {
                  return DropdownMenuItem(
                    value: statut,
                    child: Text(statut),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _statutSelectionne = val!;
                  });
                },
                decoration: const InputDecoration(labelText: 'Statut'),
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _soumettreFormulaire,
                      child: const Text('Enregistrer'),
                    ),
              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 12),
              const PostePeintureLiaisonCard(
                posteId: 1,
                posteNom: 'Cabine Peinture Robot 01',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../app_data.dart';
import 'operateur_mood_page.dart';

class OperateurBadgeLoginPage extends StatefulWidget {
  final String poste;
  final String conditionMachine;

  const OperateurBadgeLoginPage({
    super.key,
    required this.poste,
    required this.conditionMachine,
  });

  @override
  State<OperateurBadgeLoginPage> createState() =>
      _OperateurBadgeLoginPageState();
}

class _OperateurBadgeLoginPageState extends State<OperateurBadgeLoginPage> {
  final TextEditingController badgeController = TextEditingController();
  bool chargement = false;

  void seConnecter() {
    if (chargement) return;

    final badge = badgeController.text.trim().toUpperCase();

    if (badge.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir votre badge ou matricule.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final operateurs = AppData.operateurs.where((op) {
      final matricule = (op['matricule'] ?? '').toString().toUpperCase();
      final statut = (op['statut'] ?? 'Actif').toString().toLowerCase();
      return matricule == badge && statut == 'actif';
    }).toList();

    if (operateurs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Badge ou matricule inconnu, ou compte inactif.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final operateur = Map<String, dynamic>.from(operateurs.first);

    AppData.posteSelectionne = widget.poste;
    AppData.matriculeOperateurConnecte = badge;
    AppData.conditionMachineSelectionnee = widget.conditionMachine;

    setState(() {
      chargement = true;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OperateurMoodPage(
          operateur: operateur,
          poste: widget.poste,
          conditionMachine: widget.conditionMachine,
        ),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          chargement = false;
        });
      }
    });
  }

  @override
  void dispose() {
    badgeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Identification opérateur'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: 500,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: const Color(0xFFD71920),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFFD71920),
                  child: Icon(
                    Icons.badge,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Saisissez votre matricule',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFD71920),
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.09),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.precision_manufacturing,
                        color: Colors.orange,
                        size: 30,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Poste sélectionné',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.poste,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.edit),
                        label: const Text('Changer'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                TextField(
                  controller: badgeController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Badge / Matricule',
                    hintText: 'Exemple : OP001',
                    prefixIcon: Icon(Icons.credit_card),
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => seConnecter(),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: chargement ? null : seConnecter,
                    icon: chargement
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.arrow_forward),
                    label: Text(
                      chargement ? 'CHARGEMENT...' : 'CONTINUER',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD71920),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../app_data.dart';
import 'administrateur_home_page.dart';

class AdministrateurLoginPage extends StatefulWidget {
  const AdministrateurLoginPage({super.key});

  @override
  State<AdministrateurLoginPage> createState() =>
      _AdministrateurLoginPageState();
}

class _AdministrateurLoginPageState
    extends State<AdministrateurLoginPage> {
  final TextEditingController identifiantController =
      TextEditingController();

  final TextEditingController motDePasseController =
      TextEditingController();

  bool motDePasseCache = true;
  bool connexionEnCours = false;

  void afficherMessage(
    String message,
    Color couleur,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: couleur,
      ),
    );
  }

  void seConnecter() {
    final identifiant =
        identifiantController.text.trim().toUpperCase();

    final motDePasse =
        motDePasseController.text.trim();

    if (identifiant.isEmpty || motDePasse.isEmpty) {
      afficherMessage(
        'Veuillez saisir l’identifiant et le mot de passe.',
        Colors.orange,
      );
      return;
    }

    Map<String, dynamic>? administrateurTrouve;

    for (final administrateur in AppData.administrateurs) {
      final identifiantAdmin =
          (administrateur['identifiant'] ?? '')
              .toString()
              .toUpperCase();

      final motDePasseAdmin =
          (administrateur['motDePasse'] ?? '').toString();

      final statutAdmin =
          (administrateur['statut'] ?? '').toString();

      if (identifiantAdmin == identifiant &&
          motDePasseAdmin == motDePasse &&
          statutAdmin == 'Actif') {
        administrateurTrouve = administrateur;
        break;
      }
    }

    if (administrateurTrouve == null) {
      afficherMessage(
        'Identifiant, mot de passe incorrect ou compte inactif.',
        Colors.red,
      );
      return;
    }

    setState(() {
      connexionEnCours = true;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AdministrateurHomePage(
          administrateur: administrateurTrouve!,
        ),
      ),
    );
  }

  @override
  void dispose() {
    identifiantController.dispose();
    motDePasseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Administration'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: 480,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.blueGrey,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 46,
                  backgroundColor: Colors.blueGrey,
                  child: Icon(
                    Icons.admin_panel_settings,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Espace administrateur',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Accès réservé aux personnes autorisées.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 30),

                TextField(
                  controller: identifiantController,
                  enabled: !connexionEnCours,
                  textCapitalization:
                      TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Identifiant administrateur',
                    hintText: 'Exemple : ADMIN001',
                    prefixIcon: Icon(Icons.badge),
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => seConnecter(),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: motDePasseController,
                  enabled: !connexionEnCours,
                  obscureText: motDePasseCache,
                  onSubmitted: (_) => seConnecter(),
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: motDePasseCache
                          ? 'Afficher le mot de passe'
                          : 'Masquer le mot de passe',
                      onPressed: () {
                        setState(() {
                          motDePasseCache = !motDePasseCache;
                        });
                      },
                      icon: Icon(
                        motDePasseCache
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed:
                        connexionEnCours ? null : seConnecter,
                    icon: connexionEnCours
                        ? const SizedBox(
                            width: 21,
                            height: 21,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.login),
                    label: Text(
                      connexionEnCours
                          ? 'CONNEXION...'
                          : 'SE CONNECTER',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          Colors.blueGrey.shade300,
                      disabledForegroundColor: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.35),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.security,
                        color: Colors.orange,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Cet espace permet de gérer les comptes, les droits et la continuité de service.',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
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
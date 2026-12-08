import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'administrateur_login_page.dart';
import 'agent_maitrise_home_page.dart';
import 'leader_home_page.dart';
import 'manager_login_page.dart';
import '../app_data.dart';
import 'operateur_accueil_page.dart';
import 'qcm_accueil_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final TextEditingController _identifiantController =
      TextEditingController();

  final TextEditingController _motDePasseController =
      TextEditingController();

  bool _motDePasseVisible = false;
  bool _seSouvenir = false;
  bool _connexionEnCours = false;

  // ============================================================
  // COMPTES TEMPORAIRES
  // ============================================================

  final Map<String, Map<String, String>>
      _comptesTemporaires = {
    'OP001': {
      'motDePasse': '1234',
      'role': 'Opérateur',
      'nom': 'Jean Dupont',
    },

    'LE001': {
      'motDePasse': '1234',
      'role': 'Leader',
      'nom': 'Leader Soudure',
    },

    'AG001': {
      'motDePasse': '1234',
      'role': 'Agent de maîtrise',
      'nom': 'Agent de maîtrise',
    },

    'MA001': {
      'motDePasse': '1234',
      'role': 'Manager',
      'nom': 'Manager',
    },

    'ADMIN001': {
      'motDePasse': 'admin123',
      'role': 'Administrateur',
      'nom': 'Yamina Cherfi',
    },

    // ==========================================================
    // NOUVEAU COMPTE QCM
    // ==========================================================

    'QC001': {
      'motDePasse': '1234',
      'role': 'QCM',
      'nom': 'QCM Contrôle Qualité',
    },
  };

  @override
  void dispose() {
    _identifiantController.dispose();
    _motDePasseController.dispose();
    super.dispose();
  }

  // ============================================================
  // CONNEXION
  // ============================================================

  Future<void> _seConnecter() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _connexionEnCours = true;
    });

    await Future.delayed(
      const Duration(milliseconds: 600),
    );

    if (!mounted) {
      return;
    }

    final String identifiant =
        _identifiantController.text
            .trim()
            .toUpperCase();

    final String motDePasse =
        _motDePasseController.text.trim();

    // ==========================================================
    // 1. RECHERCHE DANS LES VRAIS OPERATEURS
    // ==========================================================

    Map<String, dynamic>? operateur;

    for (final Map<String, dynamic> item
        in AppData.operateurs) {
      final String matricule =
          (item['matricule'] ?? '')
              .toString()
              .trim()
              .toUpperCase();

      final String motDePasseOperateur =
          (item['motDePasse'] ?? '1234')
              .toString();

      final String statut =
          (item['statut'] ?? 'Actif')
              .toString()
              .trim()
              .toLowerCase();

      if (matricule == identifiant &&
          motDePasseOperateur == motDePasse &&
          statut == 'actif') {
        operateur = item;
        break;
      }
    }

    // ==========================================================
    // 2. SI C'EST UN OPERATEUR
    // ==========================================================

    if (operateur != null) {
      AppData.ouvrirSessionOperateur(operateur);

      setState(() {
        _connexionEnCours = false;
      });

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) =>
              const OperateurAccueilPage(),
        ),
      );

      return;
    }

    // ==========================================================
    // 3. RECHERCHE DANS LES AUTRES COMPTES
    // ==========================================================

    final Map<String, String>? utilisateur =
        _comptesTemporaires[identifiant];

    if (utilisateur == null ||
        utilisateur['motDePasse'] != motDePasse ||
        utilisateur['role'] == 'Opérateur') {
      setState(() {
        _connexionEnCours = false;
      });

      _afficherErreur(
        'Identifiant, mot de passe ou compte inactif.',
      );

      return;
    }

    final String role =
        utilisateur['role'] ?? '';

    final String nom =
        utilisateur['nom'] ?? '';

    setState(() {
      _connexionEnCours = false;
    });

    // ==========================================================
    // 4. OUVERTURE DE L'ESPACE CORRESPONDANT
    // ==========================================================

    await _ouvrirPageBienvenue(
      nom: nom,
      role: role,
    );
  }

  // ============================================================
  // PAGE DE BIENVENUE
  // ============================================================

  Future<void> _ouvrirPageBienvenue({
    required String nom,
    required String role,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return WelcomePage(
            nom: nom,
            role: role,
          );
        },
      ),
    );
  }

  // ============================================================
  // MESSAGE ERREUR
  // ============================================================

  void _afficherErreur(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor:
              const Color(0xFFB00020),
          content: Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message),
              ),
            ],
          ),
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool grandEcran =
              constraints.maxWidth >= 900;

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF9FAFB),
                  Color(0xFFF1F3F5),
                  Color(0xFFE9ECEF),
                ],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight:
                        constraints.maxHeight - 48,
                  ),
                  child: Center(
                    child: grandEcran
                        ? _buildGrandEcran()
                        : _buildPetitEcran(),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // GRAND ECRAN
  // ============================================================

  Widget _buildGrandEcran() {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 1100,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.10),
            blurRadius: 40,
            offset:
                const Offset(0, 16),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPresentation(),
          ),
          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.all(48),
              child: _buildFormulaire(),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PETIT ECRAN
  // ============================================================

  Widget _buildPetitEcran() {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 520,
      ),
      padding:
          const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.08),
            blurRadius: 30,
            offset:
                const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildPetitLogo(),
          const SizedBox(height: 32),
          _buildFormulaire(),
        ],
      ),
    );
  }

  // ============================================================
  // PRESENTATION
  // ============================================================

  Widget _buildPresentation() {
    return Container(
      constraints:
          const BoxConstraints(
        minHeight: 640,
      ),
      padding:
          const EdgeInsets.all(50),
      decoration:
          const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFD71920),
            Color(0xFF9B1117),
          ],
        ),
        borderRadius:
            BorderRadius.only(
          topLeft:
              Radius.circular(32),
          bottomLeft:
              Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Container(
            width: 170,
            height: 170,
            padding:
                const EdgeInsets.all(24),
            decoration:
                BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(36),
              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withOpacity(0.18),
                  blurRadius: 25,
                  offset:
                      const Offset(0, 10),
                ),
              ],
            ),
            child: Image.asset(
              'assets/logo.png',
              fit: BoxFit.contain,
              errorBuilder: (
                context,
                error,
                stackTrace,
              ) {
                return const Icon(
                  Icons.factory_rounded,
                  size: 90,
                  color:
                      Color(0xFFD71920),
                );
              },
            ),
          ),
          const SizedBox(height: 35),
          const Text(
            'HYOUJUN SUBI',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight:
                  FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Digitalisation des standards de production',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight:
                  FontWeight.w500,
            ),
          ),
          const SizedBox(height: 35),
          Container(
            height: 1,
            color: Colors.white
                .withOpacity(0.35),
          ),
          const SizedBox(height: 30),
          const Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                Icons.security_rounded,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Connexion sécurisée à votre espace professionnel',
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PETIT LOGO
  // ============================================================

  Widget _buildPetitLogo() {
    return Column(
      children: [
        Container(
          width: 125,
          height: 125,
          padding:
              const EdgeInsets.all(18),
          decoration:
              BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(28),
            border: Border.all(
              color:
                  const Color(0xFFE5E7EB),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withOpacity(0.07),
                blurRadius: 18,
                offset:
                    const Offset(0, 7),
              ),
            ],
          ),
          child: Image.asset(
            'assets/logo.png',
            fit: BoxFit.contain,
            errorBuilder: (
              context,
              error,
              stackTrace,
            ) {
              return const Icon(
                Icons.factory_rounded,
                size: 70,
                color:
                    Color(0xFFD71920),
              );
            },
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'HYOUJUN SUBI',
          textAlign:
              TextAlign.center,
          style: TextStyle(
            fontSize: 29,
            fontWeight:
                FontWeight.w900,
            letterSpacing: 1.5,
            color:
                Color(0xFF202124),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Digitalisation des standards de production',
          textAlign:
              TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color:
                Color(0xFF636E72),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // FORMULAIRE
  // ============================================================

  Widget _buildFormulaire() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Connexion',
            style: TextStyle(
              fontSize: 30,
              fontWeight:
                  FontWeight.w800,
              color:
                  Color(0xFF202124),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Saisissez vos identifiants pour accéder à votre espace.',
            style: TextStyle(
              fontSize: 15,
              color:
                  Color(0xFF636E72),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32),

          // IDENTIFIANT
          TextFormField(
            controller:
                _identifiantController,
            enabled:
                !_connexionEnCours,
            textInputAction:
                TextInputAction.next,
            textCapitalization:
                TextCapitalization.characters,
            decoration:
                const InputDecoration(
              labelText:
                  'Identifiant ou matricule',
              hintText:
                  'Exemple : OP001',
              prefixIcon: Icon(
                Icons
                    .person_outline_rounded,
              ),
            ),
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Veuillez saisir votre identifiant.';
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          // MOT DE PASSE
          TextFormField(
            controller:
                _motDePasseController,
            enabled:
                !_connexionEnCours,
            obscureText:
                !_motDePasseVisible,
            textInputAction:
                TextInputAction.done,
            onFieldSubmitted: (_) {
              _seConnecter();
            },
            decoration:
                InputDecoration(
              labelText:
                  'Mot de passe',
              hintText:
                  'Saisissez votre mot de passe',
              prefixIcon:
                  const Icon(
                Icons
                    .lock_outline_rounded,
              ),
              suffixIcon:
                  IconButton(
                tooltip:
                    _motDePasseVisible
                        ? 'Masquer le mot de passe'
                        : 'Afficher le mot de passe',
                onPressed: () {
                  setState(() {
                    _motDePasseVisible =
                        !_motDePasseVisible;
                  });
                },
                icon: Icon(
                  _motDePasseVisible
                      ? Icons
                          .visibility_off_outlined
                      : Icons
                          .visibility_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Veuillez saisir votre mot de passe.';
              }

              return null;
            },
          ),

          const SizedBox(height: 10),

          // SE SOUVENIR
          Row(
            children: [
              Checkbox(
                value: _seSouvenir,
                activeColor:
                    const Color(
                        0xFFD71920),
                onChanged:
                    _connexionEnCours
                        ? null
                        : (value) {
                            setState(() {
                              _seSouvenir =
                                  value ??
                                      false;
                            });
                          },
              ),
              const Expanded(
                child: Text(
                  'Se souvenir de moi',
                  style: TextStyle(
                    color:
                        Color(0xFF4F565D),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // BOUTON CONNEXION
          ElevatedButton(
            onPressed:
                _connexionEnCours
                    ? null
                    : _seConnecter,
            child:
                AnimatedSwitcher(
              duration:
                  const Duration(
                milliseconds: 200,
              ),
              child:
                  _connexionEnCours
                      ? const SizedBox(
                          key: ValueKey(
                            'chargement',
                          ),
                          width: 25,
                          height: 25,
                          child:
                              CircularProgressIndicator(
                            strokeWidth:
                                3,
                            color: Colors
                                .white,
                          ),
                        )
                      : const Row(
                          key: ValueKey(
                            'texte',
                          ),
                          mainAxisAlignment:
                              MainAxisAlignment
                                  .center,
                          children: [
                            Icon(
                              Icons
                                  .login_rounded,
                            ),
                            SizedBox(
                                width: 10),
                            Text(
                              'SE CONNECTER',
                            ),
                          ],
                        ),
            ),
          ),

          const SizedBox(height: 30),

          const Divider(),

          const SizedBox(height: 20),

          const Text(
            'Version 1.0.0',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color:
                  Color(0xFF8B949E),
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            '© 2026 Hyoujun Subi',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color:
                  Color(0xFF8B949E),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// PAGE DE BIENVENUE
// ==================================================================

class WelcomePage extends StatefulWidget {
  final String nom;
  final String role;

  const WelcomePage({
    super.key,
    required this.nom,
    required this.role,
  });

  @override
  State<WelcomePage> createState() =>
      _WelcomePageState();
}

class _WelcomePageState
    extends State<WelcomePage> {
  @override
  void initState() {
    super.initState();

    Future.delayed(
      const Duration(
        milliseconds: 1600,
      ),
      _ouvrirEspace,
    );
  }

  // ============================================================
  // OUVERTURE ESPACE SELON LE ROLE
  // ============================================================

  void _ouvrirEspace() {
    if (!mounted) {
      return;
    }

    final Widget destination;

    switch (widget.role) {
      case 'Leader':
        destination =
            const LeaderHomePage();
        break;

      case 'Agent de maîtrise':
        destination =
            const AgentMaitriseHomePage();
        break;

      case 'Manager':
        destination =
            const ManagerLoginPage();
        break;

      case 'Administrateur':
        destination =
            const AdministrateurLoginPage();
        break;

      // ========================================================
      // NOUVEAU : ESPACE QCM
      // ========================================================

      case 'QCM':
        destination =
            const QcmAccueilPage();
        break;

      default:
        Navigator.pop(context);
        return;
    }

    Navigator.of(context)
        .pushReplacement(
      MaterialPageRoute(
        builder: (context) =>
            destination,
      ),
    );
  }

  // ============================================================
  // INTERFACE BIENVENUE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration:
            const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFFFFF),
              Color(0xFFF1F3F5),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding:
                  const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  // ICONE
                  Container(
                    width: 110,
                    height: 110,
                    decoration:
                        const BoxDecoration(
                      color:
                          Color(0xFFD71920),
                      shape:
                          BoxShape.circle,
                    ),
                    child: Icon(
                      widget.role == 'QCM'
                          ? Icons
                              .fact_check_rounded
                          : Icons
                              .person_rounded,
                      color:
                          Colors.white,
                      size: 62,
                    ),
                  ),

                  const SizedBox(
                      height: 28),

                  // BONJOUR
                  Text(
                    'Bonjour ${widget.nom}',
                    textAlign:
                        TextAlign.center,
                    style:
                        const TextStyle(
                      fontSize: 30,
                      fontWeight:
                          FontWeight.w800,
                      color:
                          Color(0xFF202124),
                    ),
                  ),

                  const SizedBox(
                      height: 10),

                  // ROLE
                  Container(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    decoration:
                        BoxDecoration(
                      color: const Color(
                              0xFFD71920)
                          .withOpacity(
                              0.10),
                      borderRadius:
                          BorderRadius
                              .circular(
                                  30),
                    ),
                    child: Text(
                      widget.role,
                      style:
                          const TextStyle(
                        color: Color(
                            0xFFD71920),
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(
                      height: 25),

                  const Text(
                    'Bienvenue sur Hyoujun Subi',
                    style: TextStyle(
                      fontSize: 18,
                      color:
                          Color(0xFF636E72),
                    ),
                  ),

                  const SizedBox(
                      height: 38),

                  const CircularProgressIndicator(
                    color:
                        Color(0xFFD71920),
                  ),

                  const SizedBox(
                      height: 18),

                  Text(
                    widget.role == 'QCM'
                        ? 'Chargement de votre espace contrôle qualité...'
                        : 'Chargement de votre espace...',
                    textAlign:
                        TextAlign.center,
                    style:
                        const TextStyle(
                      color:
                          Color(0xFF7F8C8D),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
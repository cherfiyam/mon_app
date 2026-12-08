import 'package:flutter/material.dart';

import '../app_data.dart';
import 'login_page.dart';

class QcmAccueilPage extends StatefulWidget {
  const QcmAccueilPage({super.key});

  @override
  State<QcmAccueilPage> createState() => _QcmAccueilPageState();
}

class _QcmAccueilPageState extends State<QcmAccueilPage> {
  static const Color _rouge = Color(0xFFD71920);
  static const Color _vert = Color(0xFF1B8A3E);
  static const Color _orange = Color(0xFFEF8B00);
  static const Color _texte = Color(0xFF202124);
  static const Color _gris = Color(0xFF636E72);

  final TextEditingController _vinController =
      TextEditingController();

  final Map<String, String> _reponses = {};
  final Map<String, TextEditingController> _anomalies = {};

  bool _motoChargee = false;
  bool _controleTermine = false;

  String _vin = '';
  String _modele = '';
  String _famille = '';

  /*
   * Pour commencer, les checklists sont définies ici.
   *
   * Plus tard, on pourra déplacer ces données dans AppData
   * ou les charger depuis une base de données / API.
   */
  static const Map<String, List<Map<String, String>>>
      checklistsQcm = {
    'Yamaha-X82': [
      {
        'id': 'QC-001',
        'point': 'Contrôle soudure châssis',
      },
      {
        'id': 'QC-002',
        'point': 'Contrôle montage général',
      },
      {
        'id': 'QC-003',
        'point': 'Contrôle installation électrique',
      },
      {
        'id': 'QC-004',
        'point': 'Contrôle freinage',
      },
      {
        'id': 'QC-005',
        'point': 'Contrôle serrage des éléments',
      },
    ],
    'Yamaha-X83': [
      {
        'id': 'QC-001',
        'point': 'Contrôle soudure châssis',
      },
      {
        'id': 'QC-002',
        'point': 'Contrôle montage général',
      },
      {
        'id': 'QC-003',
        'point': 'Contrôle installation électrique',
      },
      {
        'id': 'QC-006',
        'point': 'Contrôle éclairage',
      },
      {
        'id': 'QC-007',
        'point': 'Contrôle pneus',
      },
    ],
  };

  @override
  void dispose() {
    _vinController.dispose();

    for (final controller in _anomalies.values) {
      controller.dispose();
    }

    super.dispose();
  }

  List<Map<String, String>> get _checklistActuelle {
    return checklistsQcm[_modele] ?? [];
  }

  bool get _tousLesPointsControles {
    if (_checklistActuelle.isEmpty) {
      return false;
    }

    return _checklistActuelle.every(
      (item) => _reponses.containsKey(item['id']),
    );
  }

  bool get _contientKO {
    return _reponses.values.any(
      (reponse) => reponse == 'KO',
    );
  }

  bool get _controleConforme {
    return _tousLesPointsControles && !_contientKO;
  }

  void _scannerVin() {
    FocusScope.of(context).unfocus();

    final String vin =
        _vinController.text.trim().toUpperCase();

    if (vin.isEmpty) {
      _afficherMessage(
        'Veuillez saisir ou scanner un VIN.',
        erreur: true,
      );
      return;
    }

    /*
     * Simulation de recherche de moto.
     *
     * Pour l'instant :
     * - VIN commençant par X83 → Yamaha-X83
     * - tous les autres VIN → Yamaha-X82
     *
     * Plus tard, cette partie sera remplacée par une vraie
     * recherche dans AppData / API / base de données.
     */
    final String modele =
        vin.contains('X83') ? 'Yamaha-X83' : 'Yamaha-X82';

    setState(() {
      _vin = vin;
      _modele = modele;
      _famille = 'Moto finie';

      _motoChargee = true;
      _controleTermine = false;

      _reponses.clear();

      for (final controller in _anomalies.values) {
        controller.clear();
      }
    });

    _afficherMessage(
      'Moto $vin chargée.',
    );
  }

  void _selectionnerReponse(
    String id,
    String valeur,
  ) {
    setState(() {
      _reponses[id] = valeur;
    });

    if (valeur == 'OK') {
      _anomalies[id]?.clear();
    }
  }

  void _terminerControle() {
    if (!_tousLesPointsControles) {
      _afficherMessage(
        'Veuillez contrôler tous les points de la checklist.',
        erreur: true,
      );
      return;
    }

    if (_contientKO) {
      final List<String> anomaliesManquantes = [];

      for (final item in _checklistActuelle) {
        final String id = item['id'] ?? '';

        if (_reponses[id] == 'KO') {
          final String detail =
              _anomalies[id]?.text.trim() ?? '';

          if (detail.isEmpty) {
            anomaliesManquantes.add(id);
          }
        }
      }

      if (anomaliesManquantes.isNotEmpty) {
        _afficherMessage(
          'Veuillez renseigner le détail de chaque anomalie KO.',
          erreur: true,
        );
        return;
      }
    }

    setState(() {
      _controleTermine = true;
    });

    _afficherResultat();
  }

  void _afficherResultat() {
    final bool conforme = _controleConforme;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Row(
            children: [
              Icon(
                conforme
                    ? Icons.check_circle_rounded
                    : Icons.warning_rounded,
                color: conforme ? _vert : _rouge,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  conforme
                      ? 'CONFORME'
                      : 'NON CONFORME',
                  style: TextStyle(
                    color: conforme ? _vert : _rouge,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            conforme
                ? 'La moto $_vin est conforme aux contrôles effectués.'
                : 'La moto $_vin présente une ou plusieurs anomalies.',
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _rouge,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'FERMER',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _nouvelleMoto() {
    setState(() {
      _vinController.clear();

      _vin = '';
      _modele = '';
      _famille = '';

      _motoChargee = false;
      _controleTermine = false;

      _reponses.clear();

      for (final controller in _anomalies.values) {
        controller.clear();
      }
    });

    FocusScope.of(context).unfocus();
  }

  Future<void> _seDeconnecter() async {
    final bool? confirmer = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Déconnexion'),
          content: const Text(
            'Voulez-vous vraiment vous déconnecter ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('ANNULER'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _rouge,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('SE DÉCONNECTER'),
            ),
          ],
        );
      },
    );

    if (confirmer != true || !mounted) {
      return;
    }

    /*
     * Pour l'instant le compte QCM est temporaire et ne possède
     * pas encore de session dédiée dans AppData.
     *
     * On revient donc simplement au LoginPage.
     */
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (context) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  void _afficherMessage(
    String message, {
    bool erreur = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor:
              erreur ? const Color(0xFFB00020) : _vert,
          content: Row(
            children: [
              Icon(
                erreur
                    ? Icons.error_outline
                    : Icons.check_circle_outline,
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

  @override
  Widget build(BuildContext context) {
    final String nomQcm =
        'QCM Contrôle Qualité';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _texte,
        elevation: 0,
        title: const Text(
          'Espace QCM',
          style: TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Text(
                nomQcm,
                style: const TextStyle(
                  color: _gris,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: _seDeconnecter,
            icon: const Icon(
              Icons.logout_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool compact =
                constraints.maxWidth < 720;

            return SingleChildScrollView(
              padding: EdgeInsets.all(
                compact ? 12 : 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1180,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      _BandeauQcm(
                        compact: compact,
                      ),
                      const SizedBox(height: 16),
                      _ZoneScan(
                        controller: _vinController,
                        compact: compact,
                        motoChargee: _motoChargee,
                        onScanner: _scannerVin,
                      ),
                      if (_motoChargee) ...[
                        const SizedBox(height: 16),
                        _InformationsMoto(
                          vin: _vin,
                          modele: _modele,
                          famille: _famille,
                          compact: compact,
                        ),
                        const SizedBox(height: 16),
                        _ChecklistSection(
                          compact: compact,
                          checklist: _checklistActuelle,
                          reponses: _reponses,
                          anomalies: _anomalies,
                          onResponse: _selectionnerReponse,
                        ),
                        const SizedBox(height: 18),
                        _ResultatControle(
                          conforme: _controleConforme,
                          controleTermine:
                              _controleTermine,
                          compact: compact,
                        ),
                        const SizedBox(height: 18),
                        _BoutonsAction(
                          compact: compact,
                          controleTermine:
                              _controleTermine,
                          onTerminer:
                              _terminerControle,
                          onNouvelleMoto:
                              _nouvelleMoto,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BandeauQcm extends StatelessWidget {
  final bool compact;

  const _BandeauQcm({
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(
        compact ? 16 : 20,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD71920),
            Color(0xFF9B1117),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD71920)
                .withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 50 : 60,
            height: compact ? 50 : 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.fact_check_rounded,
              color: Colors.white,
              size: compact ? 28 : 34,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contrôle Qualité Moto',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Contrôlez la moto finie avant validation.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.82),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneScan extends StatelessWidget {
  final TextEditingController controller;
  final bool compact;
  final bool motoChargee;
  final VoidCallback onScanner;

  const _ZoneScan({
    required this.controller,
    required this.compact,
    required this.motoChargee,
    required this.onScanner,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(
        compact ? 18 : 26,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE2E6EA),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.qr_code_scanner_rounded,
            size: compact ? 54 : 68,
            color: const Color(0xFFD71920),
          ),
          const SizedBox(height: 12),
          Text(
            motoChargee
                ? 'VIN contrôlé'
                : 'Scanner le VIN de la moto',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 25 : 32,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF202124),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Scannez le code VIN ou saisissez-le manuellement.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF636E72),
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: controller,
            textCapitalization:
                TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onScanner(),
            decoration: InputDecoration(
              labelText: 'VIN',
              hintText: 'Exemple : X82-2026-0001',
              prefixIcon: const Icon(
                Icons.directions_bike_rounded,
              ),
              suffixIcon: IconButton(
                tooltip: 'Charger le VIN',
                onPressed: onScanner,
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor:
                    const Color(0xFFD71920),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
              onPressed: onScanner,
              icon: const Icon(
                Icons.qr_code_scanner_rounded,
              ),
              label: const Text(
                'SCANNER / CHARGER LE VIN',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InformationsMoto extends StatelessWidget {
  final String vin;
  final String modele;
  final String famille;
  final bool compact;

  const _InformationsMoto({
    required this.vin,
    required this.modele,
    required this.famille,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(
        compact ? 16 : 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE2E6EA),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Moto identifiée',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: Color(0xFF202124),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InformationItem(
                icon: Icons.qr_code_rounded,
                titre: 'VIN',
                valeur: vin,
              ),
              _InformationItem(
                icon: Icons.two_wheeler_rounded,
                titre: 'Modèle',
                valeur: modele,
              ),
              _InformationItem(
                icon: Icons.category_outlined,
                titre: 'Famille',
                valeur: famille,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InformationItem extends StatelessWidget {
  final IconData icon;
  final String titre;
  final String valeur;

  const _InformationItem({
    required this.icon,
    required this.titre,
    required this.valeur,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: 190,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: const Color(0xFFD71920),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF636E72),
                  ),
                ),
                Text(
                  valeur,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF202124),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistSection extends StatelessWidget {
  final bool compact;
  final List<Map<String, String>> checklist;
  final Map<String, String> reponses;
  final Map<String, TextEditingController> anomalies;
  final void Function(String id, String valeur)
      onResponse;

  const _ChecklistSection({
    required this.compact,
    required this.checklist,
    required this.reponses,
    required this.anomalies,
    required this.onResponse,
  });

  @override
  Widget build(BuildContext context) {
    if (checklist.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Text(
          'Aucune checklist configurée pour ce modèle.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFB00020),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(
        compact ? 16 : 22,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE2E6EA),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                color: Color(0xFFD71920),
                size: 28,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Checklist contrôle qualité',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF202124),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F5),
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: Text(
                  '${reponses.length}/${checklist.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...checklist.map(
            (item) {
              final String id = item['id'] ?? '';
              final String point =
                  item['point'] ?? '';

              anomalies.putIfAbsent(
                id,
                () => TextEditingController(),
              );

              return _PointControle(
                id: id,
                point: point,
                reponse: reponses[id],
                anomalieController:
                    anomalies[id]!,
                onResponse: (valeur) {
                  onResponse(id, valeur);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PointControle extends StatelessWidget {
  final String id;
  final String point;
  final String? reponse;
  final TextEditingController anomalieController;
  final ValueChanged<String> onResponse;

  const _PointControle({
    required this.id,
    required this.point,
    required this.reponse,
    required this.anomalieController,
    required this.onResponse,
  });

  @override
  Widget build(BuildContext context) {
    final bool ok = reponse == 'OK';
    final bool ko = reponse == 'KO';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ko
            ? const Color(0xFFFFF4F4)
            : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: ko
              ? const Color(0xFFE57373)
              : const Color(0xFFE2E6EA),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD71920)
                      .withOpacity(0.10),
                  borderRadius:
                      BorderRadius.circular(9),
                ),
                child: Text(
                  id,
                  style: const TextStyle(
                    color: Color(0xFFD71920),
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  point,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF202124),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _BoutonReponse(
                  label: 'OK',
                  icon: Icons.check_circle_outline,
                  couleur: const Color(0xFF1B8A3E),
                  selectionne: ok,
                  onTap: () => onResponse('OK'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BoutonReponse(
                  label: 'KO',
                  icon: Icons.cancel_outlined,
                  couleur: const Color(0xFFD71920),
                  selectionne: ko,
                  onTap: () => onResponse('KO'),
                ),
              ),
            ],
          ),
          if (ko) ...[
            const SizedBox(height: 14),
            TextField(
              controller: anomalieController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Détail de l’anomalie',
                hintText:
                    'Décrivez précisément le défaut constaté...',
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(
                    bottom: 42,
                  ),
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFD71920),
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(13),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BoutonReponse extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color couleur;
  final bool selectionne;
  final VoidCallback onTap;

  const _BoutonReponse({
    required this.label,
    required this.icon,
    required this.couleur,
    required this.selectionne,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selectionne
          ? couleur
          : couleur.withOpacity(0.07),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: couleur.withOpacity(
                selectionne ? 1 : 0.35,
              ),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: selectionne
                    ? Colors.white
                    : couleur,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: selectionne
                      ? Colors.white
                      : couleur,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultatControle extends StatelessWidget {
  final bool conforme;
  final bool controleTermine;
  final bool compact;

  const _ResultatControle({
    required this.conforme,
    required this.controleTermine,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    if (!controleTermine) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        compact ? 18 : 24,
      ),
      decoration: BoxDecoration(
        color: conforme
            ? const Color(0xFFEAF7EF)
            : const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: conforme
              ? const Color(0xFF8CCDA3)
              : const Color(0xFFE57373),
        ),
      ),
      child: Row(
        children: [
          Icon(
            conforme
                ? Icons.verified_rounded
                : Icons.dangerous_rounded,
            color: conforme
                ? const Color(0xFF1B8A3E)
                : const Color(0xFFD71920),
            size: 42,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  conforme
                      ? 'CONFORME'
                      : 'NON CONFORME',
                  style: TextStyle(
                    fontSize: compact ? 22 : 28,
                    fontWeight: FontWeight.w900,
                    color: conforme
                        ? const Color(0xFF1B8A3E)
                        : const Color(0xFFD71920),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  conforme
                      ? 'Tous les points contrôlés sont conformes.'
                      : 'Une ou plusieurs anomalies ont été constatées.',
                  style: const TextStyle(
                    color: Color(0xFF636E72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BoutonsAction extends StatelessWidget {
  final bool compact;
  final bool controleTermine;
  final VoidCallback onTerminer;
  final VoidCallback onNouvelleMoto;

  const _BoutonsAction({
    required this.compact,
    required this.controleTermine,
    required this.onTerminer,
    required this.onNouvelleMoto,
  });

  @override
  Widget build(BuildContext context) {
    if (controleTermine) {
      return SizedBox(
        width: double.infinity,
        height: 58,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor:
                const Color(0xFFD71920),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: onNouvelleMoto,
          icon: const Icon(
            Icons.qr_code_scanner_rounded,
          ),
          label: const Text(
            'CONTRÔLER LA MOTO SUIVANTE',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 58,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor:
              const Color(0xFF1B8A3E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: onTerminer,
        icon: const Icon(
          Icons.check_circle_rounded,
        ),
        label: const Text(
          'VALIDER LE CONTRÔLE',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
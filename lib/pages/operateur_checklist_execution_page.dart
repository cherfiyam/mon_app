import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app_data.dart';

class OperateurChecklistExecutionPage extends StatefulWidget {
  final Map<String, dynamic> checklist;

  const OperateurChecklistExecutionPage({
    super.key,
    required this.checklist,
  });

  @override
  State<OperateurChecklistExecutionPage> createState() =>
      _OperateurChecklistExecutionPageState();
}

class _OperateurChecklistExecutionPageState
    extends State<OperateurChecklistExecutionPage> {
  late final List<String> _points;
  late final List<bool?> _reponses;
  late final List<TextEditingController> _observations;
  late final List<XFile?> _photos;
  late final List<String?> _problemesSelectionnes;
  String? _codeBarresArticle;

  // Chronomètre de chaque anomalie.
  late final List<Duration> _durees;
  late final List<DateTime?> _debutCompteurs;
  late final List<Timer?> _timers;

  final ImagePicker _imagePicker = ImagePicker();

  bool _enregistrementEnCours = false;

  static const Color _rouge = Color(0xFFD71920);
  static const Color _vert = Color(0xFF15803D);
  static const Color _orange = Color(0xFFF59E0B);
  static const Color _texte = Color(0xFF202124);

  @override
  void initState() {
    super.initState();

    final List<dynamic> source =
        (widget.checklist['points'] as List<dynamic>?) ?? const [];

    _points = source.map((point) => point.toString()).toList();

    _reponses = List<bool?>.filled(_points.length, null);

    _observations = List.generate(
      _points.length,
      (_) => TextEditingController(),
    );

    _photos = List<XFile?>.filled(_points.length, null);
    _problemesSelectionnes = List<String?>.filled(_points.length, null);

    _durees = List<Duration>.filled(
      _points.length,
      Duration.zero,
    );

    _debutCompteurs = List<DateTime?>.filled(
      _points.length,
      null,
    );

    _timers = List<Timer?>.filled(
      _points.length,
      null,
    );
  }

  @override
  void dispose() {
    for (final controller in _observations) {
      controller.dispose();
    }

    for (final timer in _timers) {
      timer?.cancel();
    }

    super.dispose();
  }

  int get _nombreRepondu =>
      _reponses.where((r) => r != null).length;

  int get _nombreAnomalies =>
      _reponses.where((r) => r == false).length;

  double get _progression =>
      _points.isEmpty ? 0 : _nombreRepondu / _points.length;

  bool get _toutEstRenseigne =>
      _points.isNotEmpty && _reponses.every((r) => r != null);

  String _categoriePour(String point, int index) {
    final p = point.toLowerCase();

    const securite = [
      'sécur',
      'secur',
      'epi',
      'protection',
      'arrêt',
      'arret',
      'urgence',
      'barrière',
      'barriere',
      'porte',
      'capot',
      'zone',
      'risque',
    ];

    if (securite.any(p.contains)) {
      return 'Sécurité';
    }

    return index < (_points.length / 2).ceil()
        ? 'Sécurité'
        : 'Machine';
  }

  List<String> _problemesConnusPour(int index) {
    final poste = AppData.posteOperateurConnecte;
    final codeBarres = _codeBarresArticle;
    final problemes = AppData.anomaliesProduction.where((a) {
      if ((a['poste'] ?? '').toString() != poste) return false;
      final modele = (a['modele'] ?? '').toString();
      return codeBarres == null || codeBarres.isEmpty || modele.isEmpty || modele == codeBarres;
    }).map((a) => (a['probleme'] ?? '').toString().trim())
      .where((p) => p.isNotEmpty).toSet().toList()..sort();
    if (!problemes.contains('Autre problème')) problemes.add('Autre problème');
    return problemes;
  }

  Future<void> _scannerCodeBarres() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const _ScannerCodeBarresPage()),
    );
    if (code == null || code.trim().isEmpty || !mounted) return;
    setState(() {
      _codeBarresArticle = code.trim();
      // Le changement d’article peut changer les problèmes connus.
      for (int i = 0; i < _problemesSelectionnes.length; i++) {
        _problemesSelectionnes[i] = null;
      }
    });
  }

  // ============================================================
  // PHOTO
  // ============================================================

  Future<void> _prendrePhoto(int index) async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo == null || !mounted) return;

      setState(() {
        _photos[index] = photo;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Impossible d’ouvrir la caméra. Vérifiez les autorisations.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // CHRONOMÈTRE
  // ============================================================

  void _demarrerCompteur(int index) {
    if (_reponses[index] != false) return;

    if (_timers[index] != null) return;

    final maintenant = DateTime.now();

    setState(() {
      _debutCompteurs[index] = maintenant;

      _timers[index] = Timer.periodic(
        const Duration(seconds: 1),
        (_) {
          if (!mounted) return;

          final debut = _debutCompteurs[index];

          if (debut == null) return;

          setState(() {
            _durees[index] = DateTime.now().difference(debut);
          });
        },
      );
    });
  }

  void _arreterCompteur(int index) {
    final timer = _timers[index];

    timer?.cancel();

    final debut = _debutCompteurs[index];

    setState(() {
      if (debut != null) {
        _durees[index] = DateTime.now().difference(debut);
      }

      _timers[index] = null;
      _debutCompteurs[index] = null;
    });
  }

  void _resetCompteur(int index) {
    _timers[index]?.cancel();

    _timers[index] = null;
    _debutCompteurs[index] = null;
    _durees[index] = Duration.zero;
  }

  bool _compteurEnCours(int index) {
    return _timers[index] != null;
  }

  String _formaterDuree(Duration duree) {
    final heures = duree.inHours.toString().padLeft(2, '0');
    final minutes =
        (duree.inMinutes % 60).toString().padLeft(2, '0');
    final secondes =
        (duree.inSeconds % 60).toString().padLeft(2, '0');

    return '$heures:$minutes:$secondes';
  }

  // ============================================================
  // CHANGEMENT REPONSE
  // ============================================================

  void _changerReponse(int index, bool valeur) {
    setState(() {
      _reponses[index] = valeur;

      // Si on repasse l'anomalie à OK,
      // on arrête et remet le compteur à zéro.
      if (valeur == true) {
        _resetCompteur(index);
        _observations[index].clear();
        _photos[index] = null;
        _problemesSelectionnes[index] = null;
      }
    });
  }

  // ============================================================
  // ENREGISTREMENT
  // ============================================================

  Future<void> _enregistrer() async {
    if (!_toutEstRenseigne) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Répondez à tous les contrôles avant de valider.',
            ),
          ),
        );

      return;
    }

    // On arrête tous les chronomètres encore actifs
    // avant de sauvegarder.
    for (int i = 0; i < _points.length; i++) {
      if (_compteurEnCours(i)) {
        _arreterCompteur(i);
      }
    }

    setState(() {
      _enregistrementEnCours = true;
    });

    await Future.delayed(
      const Duration(milliseconds: 350),
    );

    final DateTime maintenant = DateTime.now();

    final String checklistId =
        (widget.checklist['id'] ?? '').toString();

    final String checklistTitre =
        (widget.checklist['titre'] ?? 'Checklist').toString();

    AppData.compteurChecklist++;

    // ==========================================================
    // HISTORIQUE CHECKLIST
    // ==========================================================

    AppData.historiqueChecklists.insert(
      0,
      {
        'numero': AppData.compteurChecklist,
        'matricule': AppData.matriculeOperateurConnecte,
        'nom': AppData.nomOperateurConnecte,
        'prenom': AppData.prenomOperateurConnecte,
        'atelier': AppData.atelierOperateurConnecte,
        'ligne': AppData.ligneOperateurConnecte,
        'poste': AppData.posteOperateurConnecte,
        'humeur': AppData.humeurSelectionnee,
        'checklistId': checklistId,
        'checklist': checklistTitre,
        'dateHeure': maintenant.toIso8601String(),
        'date':
            '${maintenant.day.toString().padLeft(2, '0')}/'
            '${maintenant.month.toString().padLeft(2, '0')}/'
            '${maintenant.year}',
        'heure':
            '${maintenant.hour.toString().padLeft(2, '0')}:'
            '${maintenant.minute.toString().padLeft(2, '0')}',
        'statut':
            _nombreAnomalies == 0 ? 'Conforme' : 'Anomalie',
        'anomalies': _nombreAnomalies,
        'reponses': List<bool?>.from(_reponses),
        'observations':
            _observations.map((c) => c.text.trim()).toList(),

        // Durées des anomalies.
        'dureesAnomalies': _durees
            .map((duree) => duree.inSeconds)
            .toList(),
      },
    );

    // ==========================================================
    // ENREGISTREMENT DES ANOMALIES
    // ==========================================================

    for (int i = 0; i < _points.length; i++) {
      if (_reponses[i] != false) continue;

      final Duration duree = _durees[i];

      AppData.anomaliesProduction.insert(
        0,
        {
          'date':
              '${maintenant.day.toString().padLeft(2, '0')}/'
              '${maintenant.month.toString().padLeft(2, '0')}/'
              '${maintenant.year}',

          'ligne': AppData.ligneOperateurConnecte,

          'modele': _codeBarresArticle ?? '',
          'codeBarres': _codeBarresArticle ?? '',

          'poste': AppData.posteOperateurConnecte,

          'probleme': _problemesSelectionnes[i] ?? _points[i],
          'pointChecklist': _points[i],

          'commentaire':
              _observations[i].text.trim(),

          'action': '',

          'priorite': 'Moyenne',

          'statut': 'Ouvert',

          'declarePar':
              AppData.nomOperateurConnecte,

          'service': 'À traiter',

          'photo': _photos[i]?.path ?? '',

          // Durée du compteur en secondes.
          'compteurSecondes':
              duree.inSeconds,

          // Durée lisible.
          'compteur':
              _formaterDuree(duree),

          'checklist': checklistTitre,

          'checklistNumero':
              AppData.compteurChecklist,
        },
      );
    }

    // ==========================================================
    // CHECKLIST TERMINEE
    // ==========================================================

    AppData.checklistDone[
        '${AppData.matriculeOperateurConnecte}|$checklistId'] = true;

    if (!mounted) return;

    setState(() {
      _enregistrementEnCours = false;
    });

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: Icon(
          _nombreAnomalies == 0
              ? Icons.check_circle_rounded
              : Icons.warning_amber_rounded,
          color: _nombreAnomalies == 0
              ? _vert
              : _orange,
          size: 58,
        ),
        title: Text(
          _nombreAnomalies == 0
              ? 'Checklist conforme'
              : 'Checklist enregistrée',
        ),
        content: Text(
          _nombreAnomalies == 0
              ? 'Tous les contrôles sont conformes.'
              : '$_nombreAnomalies anomalie(s) ont été enregistrée(s).',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('TERMINER'),
          ),
        ],
      ),
    );

    if (mounted) {
      Navigator.pop(context);
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final String titre =
        (widget.checklist['titre'] ?? 'Checklist').toString();

    final List<int> securite = [];
    final List<int> machine = [];

    for (int i = 0; i < _points.length; i++) {
      (_categoriePour(_points[i], i) == 'Sécurité'
              ? securite
              : machine)
          .add(i);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),

      appBar: AppBar(
        title: const Text(
          'Checklist opérateur',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _texte,
        elevation: 0,
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool desktop =
                constraints.maxWidth >= 900;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(
                      desktop ? 22 : 12,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(
                          maxWidth: 1280,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                          children: [
                            _EnteteChecklist(
                              titre: titre,
                              nombrePoints: _points.length,
                              progression: _progression,
                              anomalies: _nombreAnomalies,
                              codeBarres: _codeBarresArticle,
                              onScanCodeBarres: _scannerCodeBarres,
                            ),

                            SizedBox(
                              height:
                                  desktop ? 18 : 12,
                            ),

                            if (desktop)
                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child:
                                        _SectionControle(
                                      titre: 'Sécurité',
                                      icone: Icons
                                          .shield_outlined,
                                      indices: securite,
                                      points: _points,
                                      reponses:
                                          _reponses,
                                      observations:
                                          _observations,
                                      photos: _photos,
                                      problemesSelectionnes: _problemesSelectionnes,
                                      problemesConnusPour: _problemesConnusPour,
                                      onProblemeChanged: (index, probleme) {
                                        setState(() => _problemesSelectionnes[index] = probleme);
                                      },
                                      durees: _durees,
                                      compteursEnCours:
                                          _timers,
                                      onChanged:
                                          _changerReponse,
                                      onTakePhoto:
                                          _prendrePhoto,
                                      onStartTimer:
                                          _demarrerCompteur,
                                      onStopTimer:
                                          _arreterCompteur,
                                      formatDuration:
                                          _formaterDuree,
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 18,
                                  ),

                                  Expanded(
                                    child:
                                        _SectionControle(
                                      titre: 'Machine',
                                      icone: Icons
                                          .precision_manufacturing_outlined,
                                      indices: machine,
                                      points: _points,
                                      reponses:
                                          _reponses,
                                      observations:
                                          _observations,
                                      photos: _photos,
                                      problemesSelectionnes: _problemesSelectionnes,
                                      problemesConnusPour: _problemesConnusPour,
                                      onProblemeChanged: (index, probleme) {
                                        setState(() => _problemesSelectionnes[index] = probleme);
                                      },
                                      durees: _durees,
                                      compteursEnCours:
                                          _timers,
                                      onChanged:
                                          _changerReponse,
                                      onTakePhoto:
                                          _prendrePhoto,
                                      onStartTimer:
                                          _demarrerCompteur,
                                      onStopTimer:
                                          _arreterCompteur,
                                      formatDuration:
                                          _formaterDuree,
                                    ),
                                  ),
                                ],
                              )
                            else ...[
                              _SectionControle(
                                titre: 'Sécurité',
                                icone:
                                    Icons.shield_outlined,
                                indices: securite,
                                points: _points,
                                reponses: _reponses,
                                observations:
                                    _observations,
                                photos: _photos,
                                problemesSelectionnes: _problemesSelectionnes,
                                problemesConnusPour: _problemesConnusPour,
                                onProblemeChanged: (index, probleme) {
                                  setState(() => _problemesSelectionnes[index] = probleme);
                                },
                                durees: _durees,
                                compteursEnCours:
                                    _timers,
                                onChanged:
                                    _changerReponse,
                                onTakePhoto:
                                    _prendrePhoto,
                                onStartTimer:
                                    _demarrerCompteur,
                                onStopTimer:
                                    _arreterCompteur,
                                formatDuration:
                                    _formaterDuree,
                              ),

                              const SizedBox(
                                height: 12,
                              ),

                              _SectionControle(
                                titre: 'Machine',
                                icone: Icons
                                    .precision_manufacturing_outlined,
                                indices: machine,
                                points: _points,
                                reponses: _reponses,
                                observations:
                                    _observations,
                                photos: _photos,
                                problemesSelectionnes: _problemesSelectionnes,
                                problemesConnusPour: _problemesConnusPour,
                                onProblemeChanged: (index, probleme) {
                                  setState(() => _problemesSelectionnes[index] = probleme);
                                },
                                durees: _durees,
                                compteursEnCours:
                                    _timers,
                                onChanged:
                                    _changerReponse,
                                onTakePhoto:
                                    _prendrePhoto,
                                onStartTimer:
                                    _demarrerCompteur,
                                onStopTimer:
                                    _arreterCompteur,
                                formatDuration:
                                    _formaterDuree,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // ==================================================
                // BOUTON VALIDER
                // ==================================================

                Container(
                  color: Colors.white,
                  padding: EdgeInsets.fromLTRB(
                    desktop ? 22 : 12,
                    12,
                    desktop ? 22 : 12,
                    16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(
                        maxWidth: 1280,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton.icon(
                          onPressed:
                              _enregistrementEnCours
                                  ? null
                                  : _enregistrer,
                          icon:
                              _enregistrementEnCours
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth: 3,
                                        color:
                                            Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons
                                          .task_alt_rounded,
                                    ),
                          label: Text(
                            _enregistrementEnCours
                                ? 'ENREGISTREMENT...'
                                : 'VALIDER LA CHECKLIST',
                          ),
                          style:
                              FilledButton.styleFrom(
                            backgroundColor: _rouge,
                            textStyle:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ================================================================
// ENTETE CHECKLIST
// ================================================================

class _EnteteChecklist extends StatelessWidget {
  final String titre;
  final int nombrePoints;
  final double progression;
  final int anomalies;
  final String? codeBarres;
  final VoidCallback onScanCodeBarres;

  const _EnteteChecklist({
    required this.titre,
    required this.nombrePoints,
    required this.progression,
    required this.anomalies,
    required this.codeBarres,
    required this.onScanCodeBarres,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE3E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w900,
              color: Color(0xFF202124),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            '${AppData.atelierOperateurConnecte} • '
            '${AppData.ligneOperateurConnecte} • '
            '${AppData.posteOperateurConnecte}',
            style: const TextStyle(
              color: Color(0xFF667085),
            ),
          ),

          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD7E3F4)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onScanCodeBarres,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    label: Text(
                      codeBarres == null || codeBarres!.isEmpty
                          ? 'SCANNER LE CODE-BARRES'
                          : 'ARTICLE : $codeBarres',
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      side: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
                      textStyle: const TextStyle(fontWeight: FontWeight.w900),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                if (codeBarres != null && codeBarres!.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF15803D)),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          LayoutBuilder(
            builder: (context, constraints) {
              final int columns =
                  constraints.maxWidth >= 760 ? 4 : 2;

              const double gap = 10;

              final double width =
                  (constraints.maxWidth -
                          gap * (columns - 1)) /
                      columns;

              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  _StatCard(
                    width: width,
                    valeur: '$nombrePoints',
                    libelle: 'Contrôles',
                    icone:
                        Icons.fact_check_outlined,
                    couleur:
                        const Color(0xFF2563EB),
                  ),

                  _StatCard(
                    width: width,
                    valeur:
                        '${(progression * 100).round()} %',
                    libelle: 'Progression',
                    icone:
                        Icons.donut_large_rounded,
                    couleur:
                        const Color(0xFF16A34A),
                  ),

                  _StatCard(
                    width: width,
                    valeur: '$anomalies',
                    libelle: 'Anomalies',
                    icone:
                        Icons.warning_amber_rounded,
                    couleur:
                        const Color(0xFFEA580C),
                  ),

                  _StatCard(
                    width: width,
                    valeur: progression >= 1
                        ? 'Terminée'
                        : 'En cours',
                    libelle: 'État',
                    icone:
                        Icons.schedule_rounded,
                    couleur:
                        const Color(0xFF7C3AED),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          ClipRRect(
            borderRadius:
                BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: progression,
              backgroundColor:
                  const Color(0xFFE7EAEE),
              valueColor:
                  const AlwaysStoppedAnimation(
                Color(0xFF16A34A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// STAT CARD
// ================================================================

class _StatCard extends StatelessWidget {
  final double width;
  final String valeur;
  final String libelle;
  final IconData icone;
  final Color couleur;

  const _StatCard({
    required this.width,
    required this.valeur,
    required this.libelle,
    required this.icone,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: couleur.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: couleur.withOpacity(0.20),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icone,
            color: couleur,
            size: 25,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  valeur,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: TextStyle(
                    color: couleur,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                Text(
                  libelle,
                  style: const TextStyle(
                    color: Color(0xFF667085),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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

// ================================================================
// SECTION CONTROLE
// ================================================================

class _SectionControle extends StatelessWidget {
  final String titre;
  final IconData icone;
  final List<int> indices;
  final List<String> points;
  final List<bool?> reponses;
  final List<TextEditingController> observations;
  final List<XFile?> photos;
  final List<String?> problemesSelectionnes;
  final List<String> Function(int index) problemesConnusPour;
  final void Function(int index, String? probleme) onProblemeChanged;

  final List<Duration> durees;
  final List<Timer?> compteursEnCours;

  final void Function(int index, bool valeur)
      onChanged;

  final void Function(int index)
      onTakePhoto;

  final void Function(int index)
      onStartTimer;

  final void Function(int index)
      onStopTimer;

  final String Function(Duration duration)
      formatDuration;

  const _SectionControle({
    required this.titre,
    required this.icone,
    required this.indices,
    required this.points,
    required this.reponses,
    required this.observations,
    required this.photos,
    required this.problemesSelectionnes,
    required this.problemesConnusPour,
    required this.onProblemeChanged,
    required this.durees,
    required this.compteursEnCours,
    required this.onChanged,
    required this.onTakePhoto,
    required this.onStartTimer,
    required this.onStopTimer,
    required this.formatDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE3E7EB),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF2F3136),
              borderRadius:
                  BorderRadius.vertical(
                top: Radius.circular(17),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icone,
                  color: Colors.white,
                  size: 22,
                ),

                const SizedBox(width: 9),

                Text(
                  titre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          if (indices.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Aucun contrôle dans cette catégorie.',
              ),
            )
          else
            ...indices.map(
              (index) => _LigneControle(
                numero: index + 1,
                texte: points[index],
                valeur: reponses[index],
                observation:
                    observations[index],
                photo: photos[index],
                problemesConnus: problemesConnusPour(index),
                problemeSelectionne: problemesSelectionnes[index],
                onProblemeChanged: (p) => onProblemeChanged(index, p),
                duree: durees[index],
                compteurEnCours:
                    compteursEnCours[index] !=
                        null,
                onChanged: (valeur) =>
                    onChanged(index, valeur),
                onTakePhoto: () =>
                    onTakePhoto(index),
                onStartTimer: () =>
                    onStartTimer(index),
                onStopTimer: () =>
                    onStopTimer(index),
                formatDuration:
                    formatDuration,
              ),
            ),
        ],
      ),
    );
  }
}

// ================================================================
// LIGNE CONTROLE
// ================================================================

class _LigneControle extends StatelessWidget {
  final int numero;
  final String texte;
  final bool? valeur;

  final TextEditingController observation;

  final XFile? photo;
  final List<String> problemesConnus;
  final String? problemeSelectionne;
  final ValueChanged<String?> onProblemeChanged;

  final Duration duree;
  final bool compteurEnCours;

  final ValueChanged<bool> onChanged;

  final VoidCallback onTakePhoto;
  final VoidCallback onStartTimer;
  final VoidCallback onStopTimer;

  final String Function(Duration duration)
      formatDuration;

  const _LigneControle({
    required this.numero,
    required this.texte,
    required this.valeur,
    required this.observation,
    required this.photo,
    required this.problemesConnus,
    required this.problemeSelectionne,
    required this.onProblemeChanged,
    required this.duree,
    required this.compteurEnCours,
    required this.onChanged,
    required this.onTakePhoto,
    required this.onStartTimer,
    required this.onStopTimer,
    required this.formatDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE8EBEF),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // ======================================================
          // NUMERO + TEXTE
          // ======================================================

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                width: 27,
                height: 27,
                alignment: Alignment.center,
                decoration:
                    const BoxDecoration(
                  color: Color(0xFF34373C),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$numero',
                  style:
                      const TextStyle(
                    color: Colors.white,
                    fontWeight:
                        FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  texte,
                  style:
                      const TextStyle(
                    color:
                        Color(0xFF202124),
                    fontWeight:
                        FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ======================================================
          // OK / NON OK
          // ======================================================

          Row(
            children: [
              Expanded(
                child: _ChoixBouton(
                  texte: 'OK',
                  icone: Icons
                      .check_circle_outline_rounded,
                  selectionne:
                      valeur == true,
                  couleur:
                      const Color(0xFF15803D),
                  onTap: () =>
                      onChanged(true),
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: _ChoixBouton(
                  texte: 'NON OK',
                  icone: Icons
                      .cancel_outlined,
                  selectionne:
                      valeur == false,
                  couleur:
                      const Color(0xFFD71920),
                  onTap: () =>
                      onChanged(false),
                ),
              ),
            ],
          ),

          // ======================================================
          // BLOC ANOMALIE
          // ======================================================

          if (valeur == false) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFED7AA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Color(0xFFEA580C), size: 22),
                      const SizedBox(width: 7),
                      const Expanded(
                        child: Text('ANOMALIE DÉTECTÉE',
                          style: TextStyle(color: Color(0xFF9A3412), fontWeight: FontWeight.w900, fontSize: 13)),
                      ),
                      Text(formatDuration(duree),
                        style: const TextStyle(color: Color(0xFF9A3412), fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final deuxColonnes = constraints.maxWidth >= 430;
                      const gap = 10.0;
                      final largeur = deuxColonnes ? (constraints.maxWidth - gap) / 2 : constraints.maxWidth;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          SizedBox(
                            width: largeur, height: 58,
                            child: OutlinedButton.icon(
                              onPressed: onTakePhoto,
                              icon: Icon(photo == null ? Icons.camera_alt_rounded : Icons.check_circle_rounded),
                              label: Text(photo == null ? 'PHOTO DU PROBLÈME' : 'PHOTO AJOUTÉE',
                                overflow: TextOverflow.ellipsis),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: photo == null ? const Color(0xFFD71920) : const Color(0xFF15803D),
                                side: BorderSide(color: photo == null ? const Color(0xFFD71920) : const Color(0xFF15803D)),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: largeur, height: 58,
                            child: DropdownButtonFormField<String>(
                              value: problemesConnus.contains(problemeSelectionne) ? problemeSelectionne : null,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: 'Problème constaté',
                                prefixIcon: const Icon(Icons.warning_amber_rounded, color: Color(0xFFEA580C)),
                                filled: true, fillColor: Colors.white,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              ),
                              hint: const Text('Sélectionner', overflow: TextOverflow.ellipsis),
                              items: problemesConnus.map((p) => DropdownMenuItem(value: p,
                                child: Text(p, overflow: TextOverflow.ellipsis))).toList(),
                              onChanged: onProblemeChanged,
                            ),
                          ),
                          SizedBox(
                            width: constraints.maxWidth, height: 58,
                            child: Container(
                              padding: const EdgeInsets.only(left: 10, right: 5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: compteurEnCours
                                    ? const Color(0xFFD71920) : const Color(0xFFE5E7EB)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.timer_outlined),
                                  const SizedBox(width: 7),
                                  Expanded(child: Text(formatDuration(duree),
                                    style: const TextStyle(fontWeight: FontWeight.w900))),
                                  FilledButton(
                                    onPressed: compteurEnCours ? onStopTimer : onStartTimer,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: compteurEnCours
                                          ? const Color(0xFFD71920) : const Color(0xFF15803D),
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                    ),
                                    child: Text(compteurEnCours ? 'STOP' : 'DÉMARRER',
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: observation,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Observation / commentaire...',
                      prefixIcon: const Icon(Icons.edit_note_rounded),
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFFED7AA)),
                      ),
                    ),
                  ),
                  if (photo != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: FutureBuilder<List<int>>(
                        future: photo!.readAsBytes(),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return Image.memory(Uint8List.fromList(snapshot.data!),
                              width: double.infinity, height: 100, fit: BoxFit.cover);
                          }
                          return const SizedBox(height: 50,
                            child: Center(child: CircularProgressIndicator()));
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScannerCodeBarresPage extends StatefulWidget {
  const _ScannerCodeBarresPage();

  @override
  State<_ScannerCodeBarresPage> createState() => _ScannerCodeBarresPageState();
}

class _ScannerCodeBarresPageState extends State<_ScannerCodeBarresPage> {
  bool _codeTrouve = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scanner article'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (_codeTrouve || capture.barcodes.isEmpty) return;
              final code = capture.barcodes.first.rawValue;
              if (code == null || code.trim().isEmpty) return;
              _codeTrouve = true;
              Navigator.of(context).pop(code.trim());
            },
          ),
          Center(
            child: Container(
              width: 290,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const Positioned(
            left: 20, right: 20, bottom: 50,
            child: Text(
              'Placez le code-barres de l’article dans le cadre',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// BOUTON OK / NON OK
// ================================================================

class _ChoixBouton extends StatelessWidget {
  final String texte;
  final IconData icone;
  final bool selectionne;
  final Color couleur;
  final VoidCallback onTap;

  const _ChoixBouton({
    required this.texte,
    required this.icone,
    required this.selectionne,
    required this.couleur,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(
        icone,
        size: 20,
      ),
      label: Text(texte),
      style:
          OutlinedButton.styleFrom(
        foregroundColor:
            selectionne
                ? Colors.white
                : couleur,
        backgroundColor:
            selectionne
                ? couleur
                : Colors.white,
        side: BorderSide(
          color: couleur,
          width: 1.5,
        ),
        padding:
            const EdgeInsets.symmetric(
          vertical: 13,
        ),
        textStyle:
            const TextStyle(
          fontWeight: FontWeight.w900,
        ),
        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(10),
        ),
      ),
    );
  }
}
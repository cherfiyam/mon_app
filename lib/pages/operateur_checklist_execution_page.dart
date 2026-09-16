import 'package:flutter/material.dart';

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
  }

  @override
  void dispose() {
    for (final controller in _observations) {
      controller.dispose();
    }
    super.dispose();
  }

  int get _nombreRepondu => _reponses.where((r) => r != null).length;
  int get _nombreAnomalies => _reponses.where((r) => r == false).length;
  double get _progression =>
      _points.isEmpty ? 0 : _nombreRepondu / _points.length;
  bool get _toutEstRenseigne =>
      _points.isNotEmpty && _reponses.every((r) => r != null);

  String _categoriePour(String point, int index) {
    final p = point.toLowerCase();
    const securite = [
      'sécur', 'secur', 'epi', 'protection', 'arrêt', 'arret', 'urgence',
      'barrière', 'barriere', 'porte', 'capot', 'zone', 'risque',
    ];
    if (securite.any(p.contains)) return 'Sécurité';
    return index < (_points.length / 2).ceil() ? 'Sécurité' : 'Machine';
  }

  Future<void> _enregistrer() async {
    if (!_toutEstRenseigne) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Répondez à tous les contrôles avant de valider.'),
          ),
        );
      return;
    }

    setState(() => _enregistrementEnCours = true);
    await Future.delayed(const Duration(milliseconds: 350));

    final DateTime maintenant = DateTime.now();
    final String checklistId = (widget.checklist['id'] ?? '').toString();
    final String checklistTitre =
        (widget.checklist['titre'] ?? 'Checklist').toString();

    AppData.compteurChecklist++;
    AppData.historiqueChecklists.insert(0, {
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
      'statut': _nombreAnomalies == 0 ? 'Conforme' : 'Anomalie',
      'anomalies': _nombreAnomalies,
      'reponses': List<bool?>.from(_reponses),
      'observations': _observations.map((c) => c.text.trim()).toList(),
    });

    AppData.checklistDone[
      '${AppData.matriculeOperateurConnecte}|$checklistId'
    ] = true;

    if (!mounted) return;
    setState(() => _enregistrementEnCours = false);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: Icon(
          _nombreAnomalies == 0
              ? Icons.check_circle_rounded
              : Icons.warning_amber_rounded,
          color: _nombreAnomalies == 0 ? _vert : _orange,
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

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final String titre =
        (widget.checklist['titre'] ?? 'Checklist').toString();
    final List<int> securite = [];
    final List<int> machine = [];
    for (int i = 0; i < _points.length; i++) {
      (_categoriePour(_points[i], i) == 'Sécurité' ? securite : machine).add(i);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text(
          'Checklist opérateur',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _texte,
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool desktop = constraints.maxWidth >= 900;
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(desktop ? 22 : 12),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1280),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _EnteteChecklist(
                              titre: titre,
                              nombrePoints: _points.length,
                              progression: _progression,
                              anomalies: _nombreAnomalies,
                            ),
                            SizedBox(height: desktop ? 18 : 12),
                            if (desktop)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _SectionControle(
                                      titre: 'Sécurité',
                                      icone: Icons.shield_outlined,
                                      indices: securite,
                                      points: _points,
                                      reponses: _reponses,
                                      observations: _observations,
                                      onChanged: _changerReponse,
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: _SectionControle(
                                      titre: 'Machine',
                                      icone: Icons.precision_manufacturing_outlined,
                                      indices: machine,
                                      points: _points,
                                      reponses: _reponses,
                                      observations: _observations,
                                      onChanged: _changerReponse,
                                    ),
                                  ),
                                ],
                              )
                            else ...[
                              _SectionControle(
                                titre: 'Sécurité',
                                icone: Icons.shield_outlined,
                                indices: securite,
                                points: _points,
                                reponses: _reponses,
                                observations: _observations,
                                onChanged: _changerReponse,
                              ),
                              const SizedBox(height: 12),
                              _SectionControle(
                                titre: 'Machine',
                                icone: Icons.precision_manufacturing_outlined,
                                indices: machine,
                                points: _points,
                                reponses: _reponses,
                                observations: _observations,
                                onChanged: _changerReponse,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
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
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: FilledButton.icon(
                          onPressed: _enregistrementEnCours ? null : _enregistrer,
                          icon: _enregistrementEnCours
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.task_alt_rounded),
                          label: Text(
                            _enregistrementEnCours
                                ? 'ENREGISTREMENT...'
                                : 'VALIDER LA CHECKLIST',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: _rouge,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w900,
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

  void _changerReponse(int index, bool valeur) {
    setState(() => _reponses[index] = valeur);
  }
}

class _EnteteChecklist extends StatelessWidget {
  final String titre;
  final int nombrePoints;
  final double progression;
  final int anomalies;

  const _EnteteChecklist({
    required this.titre,
    required this.nombrePoints,
    required this.progression,
    required this.anomalies,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
            style: const TextStyle(color: Color(0xFF667085)),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final int columns = constraints.maxWidth >= 760 ? 4 : 2;
              const double gap = 10;
              final double width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  _StatCard(
                    width: width,
                    valeur: '$nombrePoints',
                    libelle: 'Contrôles',
                    icone: Icons.fact_check_outlined,
                    couleur: const Color(0xFF2563EB),
                  ),
                  _StatCard(
                    width: width,
                    valeur: '${(progression * 100).round()} %',
                    libelle: 'Progression',
                    icone: Icons.donut_large_rounded,
                    couleur: const Color(0xFF16A34A),
                  ),
                  _StatCard(
                    width: width,
                    valeur: '$anomalies',
                    libelle: 'Anomalies',
                    icone: Icons.warning_amber_rounded,
                    couleur: const Color(0xFFEA580C),
                  ),
                  _StatCard(
                    width: width,
                    valeur: progression >= 1 ? 'Terminée' : 'En cours',
                    libelle: 'État',
                    icone: Icons.schedule_rounded,
                    couleur: const Color(0xFF7C3AED),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: progression,
              backgroundColor: const Color(0xFFE7EAEE),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF16A34A)),
            ),
          ),
        ],
      ),
    );
  }
}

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
        border: Border.all(color: couleur.withOpacity(0.20)),
      ),
      child: Row(
        children: [
          Icon(icone, color: couleur, size: 25),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valeur,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

class _SectionControle extends StatelessWidget {
  final String titre;
  final IconData icone;
  final List<int> indices;
  final List<String> points;
  final List<bool?> reponses;
  final List<TextEditingController> observations;
  final void Function(int index, bool valeur) onChanged;

  const _SectionControle({
    required this.titre,
    required this.icone,
    required this.indices,
    required this.points,
    required this.reponses,
    required this.observations,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3E7EB)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFF2F3136),
              borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
            ),
            child: Row(
              children: [
                Icon(icone, color: Colors.white, size: 22),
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
              child: Text('Aucun contrôle dans cette catégorie.'),
            )
          else
            ...indices.map(
              (index) => _LigneControle(
                numero: index + 1,
                texte: points[index],
                valeur: reponses[index],
                observation: observations[index],
                onChanged: (valeur) => onChanged(index, valeur),
              ),
            ),
        ],
      ),
    );
  }
}

class _LigneControle extends StatelessWidget {
  final int numero;
  final String texte;
  final bool? valeur;
  final TextEditingController observation;
  final ValueChanged<bool> onChanged;

  const _LigneControle({
    required this.numero,
    required this.texte,
    required this.valeur,
    required this.observation,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE8EBEF))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 27,
                height: 27,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFF34373C),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$numero',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  texte,
                  style: const TextStyle(
                    color: Color(0xFF202124),
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ChoixBouton(
                  texte: 'OK',
                  icone: Icons.check_circle_outline_rounded,
                  selectionne: valeur == true,
                  couleur: const Color(0xFF15803D),
                  onTap: () => onChanged(true),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _ChoixBouton(
                  texte: 'NON OK',
                  icone: Icons.cancel_outlined,
                  selectionne: valeur == false,
                  couleur: const Color(0xFFD71920),
                  onTap: () => onChanged(false),
                ),
              ),
            ],
          ),
          if (valeur == false) ...[
            const SizedBox(height: 10),
            TextField(
              controller: observation,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Observation / anomalie constatée...',
                prefixIcon: const Icon(Icons.edit_note_rounded),
                filled: true,
                fillColor: const Color(0xFFFFF7ED),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFFED7AA)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFFED7AA)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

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
      icon: Icon(icone, size: 20),
      label: Text(texte),
      style: OutlinedButton.styleFrom(
        foregroundColor: selectionne ? Colors.white : couleur,
        backgroundColor: selectionne ? couleur : Colors.white,
        side: BorderSide(color: couleur, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 13),
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

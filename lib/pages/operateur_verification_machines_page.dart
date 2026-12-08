import 'package:flutter/material.dart';
import '../app_data.dart';
import '../machine_injection.dart';

class OperateurVerificationMachinesPage extends StatefulWidget {
  const OperateurVerificationMachinesPage({super.key});

  @override
  State<OperateurVerificationMachinesPage> createState() =>
      _OperateurVerificationMachinesPageState();
}

class _OperateurVerificationMachinesPageState
    extends State<OperateurVerificationMachinesPage> {
  static const rouge = Color(0xFFD71920);
  int etape = 0;
  final pressions = List.generate(2, (_) => TextEditingController());
  final commentaires = List.generate(3, (_) => TextEditingController());
  final reponses = List.generate(3, (_) => <String, bool?>{});
  final anomalies = List.generate(3, (_) => <String, String?>{});

  // Démonstration : historique en mémoire seulement, perdu au redémarrage.
  static final List<Map<String, dynamic>> historiqueSession = [];

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < 3; i++) {
      for (final point in pointsDe(i)) {
        reponses[i][point] = null;
        anomalies[i][point] = null;
      }
    }
  }

  List<String> pointsDe(int i) => i < 2
      ? CatalogueInjection.machines[i].points
      : CatalogueInjection.matierePoints;

  String titreDe(int i) => i < 2
      ? CatalogueInjection.machines[i].nom
      : 'Matière plastique';

  // Photos illustratives : à remplacer par les photos de votre atelier.
  static const Map<String, String> photosControles = {
    'Absence de fuite hydraulique': 'fuite_hydraulique',
    'Absence de fuite pneumatique': 'fuite_pneumatique',
    'Température contrôlée': 'temperature',
    'Moule correctement fixé': 'moule',
    'Protections de sécurité en place': 'securite',
    'Refroidissement contrôlé': 'refroidissement',
    'Capteurs vérifiés': 'capteurs',
    'Absence de bruit anormal': 'bruit',
    'Référence matière conforme à l’ordre de fabrication': 'reference_matiere',
    'Identification et traçabilité du lot vérifiées': 'lot_matiere',
    'Emballage et matière sans contamination visible': 'contamination',
    'Séchage réalisé selon la fiche matière approuvée': 'sechage',
    'Alimentation matière correctement raccordée': 'alimentation',
    'Absence de mélange de matières non autorisé': 'melange',
    'Quantité disponible suffisante pour le lancement': 'quantite',
  };

  Widget photoDuControle(String point) {
    final fichier = photosControles[point];
    if (fichier == null) return const SizedBox.shrink();
    final chemin = 'assets/images/controles/$fichier.jpg';
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (dialogContext) => Dialog(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(point, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Image.asset(chemin, fit: BoxFit.contain),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('FERMER'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: double.infinity,
                height: 140,
                child: Image.asset(
                  chemin,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Text('Photo non disponible'),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Photo illustrative — touchez pour agrandir. Vérifiez selon la procédure atelier.',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  String codeDe(int i) => i < 2
      ? CatalogueInjection.machines[i].code
      : 'MATIERE';

  double? pressionDe(int i) {
    if (i == 2) return null;
    final valeur = double.tryParse(
      pressions[i].text.trim().replaceAll(',', '.'),
    );
    return valeur != null && valeur.isFinite ? valeur : null;
  }

  bool pressionOk(int i) => i == 2 ||
      (pressionDe(i) != null &&
          CatalogueInjection.machines[i].pressionConforme(pressionDe(i)!));

  String? erreurEtape(int i) {
    if (i < 2 && pressionDe(i) == null) {
      return 'Saisissez une pression valide pour ${titreDe(i)}.';
    }
    for (final point in pointsDe(i)) {
      if (reponses[i][point] == null) {
        return 'Répondez OK ou NON OK : $point';
      }
      if (reponses[i][point] == false && anomalies[i][point] == null) {
        return 'Sélectionnez une anomalie : $point';
      }
    }
    return null;
  }

  bool conformeEtape(int i) =>
      pressionOk(i) && reponses[i].values.every((r) => r == true);

  void message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texte)),
    );
  }

  void suivant() {
    final erreur = erreurEtape(etape);
    if (erreur != null) {
      message(erreur);
      return;
    }
    if (etape < 2) {
      setState(() => etape++);
    } else {
      enregistrer();
    }
  }

  void enregistrer() {
    for (var i = 0; i < 3; i++) {
      final erreur = erreurEtape(i);
      if (erreur != null) {
        setState(() => etape = i);
        message(erreur);
        return;
      }
    }
    final bilan = <String, dynamic>{
      'operateur': AppData.matriculeOperateurConnecte,
      'date': DateTime.now().toIso8601String(),
      'controles': List.generate(3, (i) => <String, dynamic>{
        'code': codeDe(i),
        'nom': titreDe(i),
        'pression': pressionDe(i),
        'pressionConforme': i == 2 ? null : pressionOk(i),
        'reponses': Map<String, bool?>.from(reponses[i]),
        'anomalies': Map<String, String?>.from(anomalies[i]),
        'commentaire': commentaires[i].text.trim(),
        'conforme': conformeEtape(i),
      }),
    };
    historiqueSession.add(bilan);
    final conforme = List.generate(3, conformeEtape).every((v) => v);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(conforme ? 'Contrôles enregistrés' : 'Anomalies signalées'),
        content: Text(conforme
            ? 'Les trois checklists sont complétées et conformes aux critères configurés. La mise en production reste soumise aux procédures de votre atelier.'
            : 'Les trois checklists sont enregistrées, mais au moins un contrôle est NON OK ou une pression est hors plage. Signalez les anomalies et ne démarrez pas la production sans validation selon la procédure atelier.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('REVOIR LES CONTRÔLES'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text('TERMINER'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in [...pressions, ...commentaires]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final points = pointsDe(etape);
    final listeAnomalies = etape == 2
        ? CatalogueInjection.anomaliesMatiere
        : CatalogueInjection.pannes;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Contrôle avant production'),
        backgroundColor: rouge,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Opérateur : ${AppData.matriculeOperateurConnecte}'),
              const SizedBox(height: 12),
              Text('Étape ${etape + 1} / 3',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: (etape + 1) / 3, color: rouge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(3, (i) => OutlinedButton(
                  onPressed: () => setState(() => etape = i),
                  child: Text('${i + 1}. ${titreDe(i)}'),
                )),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titreDe(etape),
                          style: Theme.of(context).textTheme.titleLarge),
                      Text('Code : ${codeDe(etape)}'),
                      if (etape < 2) ...[
                        const SizedBox(height: 16),
                        TextField(
                          controller: pressions[etape],
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Pression mesurée (bar)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 8),
                        if (pressionDe(etape) != null)
                          Text(
                            pressionOk(etape)
                                ? 'Pression dans la plage configurée'
                                : 'Pression hors plage configurée — anomalie',
                            style: TextStyle(
                              color: pressionOk(etape) ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/controles/pression.jpg',
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Seuils de démonstration uniquement : à valider pour chaque presse et point de mesure.',
                          style: TextStyle(color: Colors.deepOrange),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('Points de vérification',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...points.map((point) {
                final reponse = reponses[etape][point];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(point,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        photoDuControle(point),
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(child: ElevatedButton.icon(
                            onPressed: () => setState(() {
                              reponses[etape][point] = true;
                              anomalies[etape][point] = null;
                            }),
                            icon: const Icon(Icons.check),
                            label: const Text('OK'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: reponse == true
                                  ? Colors.green : Colors.grey.shade200,
                              foregroundColor: reponse == true
                                  ? Colors.white : Colors.black,
                            ),
                          )),
                          const SizedBox(width: 8),
                          Expanded(child: ElevatedButton.icon(
                            onPressed: () => setState(() {
                              reponses[etape][point] = false;
                            }),
                            icon: const Icon(Icons.close),
                            label: const Text('NON OK'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: reponse == false
                                  ? Colors.red : Colors.grey.shade200,
                              foregroundColor: reponse == false
                                  ? Colors.white : Colors.black,
                            ),
                          )),
                        ]),
                        if (reponse == false) ...[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            key: ValueKey('$etape-$point'),
                            initialValue: anomalies[etape][point],
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Type de panne / anomalie',
                              border: OutlineInputBorder(),
                            ),
                            items: listeAnomalies.map((p) =>
                              DropdownMenuItem(value: p, child: Text(p))
                            ).toList(),
                            onChanged: (valeur) => setState(() {
                              anomalies[etape][point] = valeur;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
              TextField(
                controller: commentaires[etape],
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Commentaire opérateur',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(children: [
                if (etape > 0) ...[
                  Expanded(child: OutlinedButton.icon(
                    onPressed: () => setState(() => etape--),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('PRÉCÉDENT'),
                  )),
                  const SizedBox(width: 10),
                ],
                Expanded(child: FilledButton.icon(
                  onPressed: suivant,
                  icon: Icon(etape == 2 ? Icons.save : Icons.arrow_forward),
                  label: Text(etape == 2 ? 'ENREGISTRER' : 'SUIVANT'),
                  style: FilledButton.styleFrom(backgroundColor: rouge),
                )),
              ]),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

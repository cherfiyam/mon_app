import 'package:flutter/material.dart';

class OperateurChecklistPage extends StatefulWidget {
  final String employeeName;

  const OperateurChecklistPage({
    super.key,
    required this.employeeName,
  });

  @override
  State<OperateurChecklistPage> createState() => _OperateurChecklistPageState();
}

class _OperateurChecklistPageState extends State<OperateurChecklistPage> {
  final Map<String, List<String>> checklistData = {
    'Sécurité': [
      'Robots de soudure',
      'Robots peinture',
      'Bras robotisés',
      'Machines CNC',
      'Presse hydraulique',
      'Machines de découpe laser',
      'Machines d’injection plastique',
    ],
    'Équipement 1': [
      'Clés à cliquet',
      'Clés plates',
      'Clés Allen',
      'Tournevis',
      'Pinces',
    ],
    'Équipement 2': [
      'Visseuses électriques',
      'Clés à choc',
      'Perceuses',
      'Multimètre',
      'Ordinateurs industriels',
      'Logiciels ECU',
    ],
    'Équipement 3': [
      'Caméras industrielles',
      'Capteurs',
      'Machines de mesure',
      'Convoyeurs',
      'Chariots',
      'Robots AGV',
      'Pistolets',
      'Cabines',
      'Clé dynamométrique',
      'Pied à coulisse',
      'Micromètres',
      'Jauges',
      'Extracteur de roulement',
      'Outil piston',
      'Fours',
      'Stations huile',
      'Outils purge frein',
      'Pompes',
    ],
  };

  final Map<String, String> statuses = {};
  final Map<String, String> anomalies = {};

  @override
  void initState() {
    super.initState();

    for (final category in checklistData.entries) {
      for (final item in category.value) {
        statuses[item] = '';
        anomalies[item] = '';
      }
    }
  }

  Color _statusColor(String status) {
    if (status == 'OK') return Colors.green;
    if (status == 'KO') return Colors.red;
    return Colors.grey;
  }

  String _statusText(String status) {
    if (status.isEmpty) return 'Non vérifié';
    return status;
  }

  Future<void> _showProblemDialog(String item) async {
    final TextEditingController controller = TextEditingController(
      text: anomalies[item],
    );

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Décrire le problème'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Élément concerné : $item',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText:
                      'Exemple : robot bloqué, fuite d’huile, outil manquant...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  statuses[item] = '';
                });
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                final description = controller.text.trim();

                if (description.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Veuillez décrire le problème'),
                    ),
                  );
                  return;
                }

                setState(() {
                  statuses[item] = 'KO';
                  anomalies[item] = description;
                });

                Navigator.pop(context);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  void validateChecklist() {
    bool hasEmpty = false;
    bool hasKo = false;

    for (final status in statuses.values) {
      if (status.isEmpty) {
        hasEmpty = true;
      }
      if (status == 'KO') {
        hasKo = true;
      }
    }

    if (hasEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez vérifier tous les éléments avant validation'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!hasKo) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Validation réussie',
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 70,
              ),
              SizedBox(height: 14),
              Text(
                'Merci ! Tout est OK ✔️',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17),
              ),
            ],
          ),
          actions: [
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Fermer'),
              ),
            ),
          ],
        ),
      );
      return;
    }

    final List<String> koItems = [];
    anomalies.forEach((key, value) {
      if ((statuses[key] == 'KO') && value.isNotEmpty) {
        koItems.add('• $key : $value');
      }
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Anomalie détectée',
          textAlign: TextAlign.center,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
                size: 70,
              ),
              const SizedBox(height: 14),
              const Text(
                'Une ou plusieurs anomalies ont été signalées.\nUne alerte sera envoyée au leader.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 18),
              if (koItems.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    koItems.join('\n'),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Fermer'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(String item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black12),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isSmall = constraints.maxWidth < 700;

            final statusText = statuses[item]!;
            final anomalyText = anomalies[item]!;

            Widget contentInfo = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Statut : ${_statusText(statusText)}',
                  style: TextStyle(
                    color: _statusColor(statusText),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (statusText == 'KO' && anomalyText.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Problème : $anomalyText',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            );

            Widget actionButtons = Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        statuses[item] = 'OK';
                        anomalies[item] = '';
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('OK'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _showProblemDialog(item);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('KO'),
                  ),
                ),
              ],
            );

            if (isSmall) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  contentInfo,
                  const SizedBox(height: 12),
                  actionButtons,
                ],
              );
            }

            return Row(
              children: [
                Expanded(
                  flex: 3,
                  child: contentInfo,
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 220,
                  child: actionButtons,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoryBlock(String category, List<String> items) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          ...items.map(_buildItemCard),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: Text('Checklist - ${widget.employeeName}'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contrôle équipements',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Vérifiez chaque élément ci-dessous et indiquez son statut.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                ...checklistData.entries.map(
                  (entry) => _buildCategoryBlock(entry.key, entry.value),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: validateChecklist,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Valider la checklist',
                      style: TextStyle(fontSize: 18),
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
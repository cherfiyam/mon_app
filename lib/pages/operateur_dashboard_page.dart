import 'package:flutter/material.dart';
import '../app_data.dart';
import 'operateur_choix_ligne_page.dart';

class OperateurDashboardPage extends StatelessWidget {
  final String employeeName;

  const OperateurDashboardPage({
    super.key,
    required this.employeeName,
  });

  void selectMood(BuildContext context, String mood, String emoji) {
    AppData.moods[employeeName] = '$emoji $mood';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$employeeName est $emoji $mood aujourd’hui'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OperateurChoixLignePage(),
      ),
    );
  }

  Widget moodBox({
    required BuildContext context,
    required String emoji,
    required String label,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () => selectMood(context, label, emoji),
      child: Container(
        width: 340,
        height: 340,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 105),
            ),
            const SizedBox(height: 20),
            Text(
              label,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Puis choisir la ligne de production',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? moodSaved = AppData.moods[employeeName];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(employeeName),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const Text(
                'Comment allez-vous aujourd’hui ?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (moodSaved != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Mood enregistré : $moodSaved',
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const SizedBox(height: 60),
              Wrap(
                spacing: 35,
                runSpacing: 35,
                alignment: WrapAlignment.center,
                children: [
                  moodBox(
                    context: context,
                    emoji: '😊',
                    label: 'Positif',
                    color: Colors.green,
                  ),
                  moodBox(
                    context: context,
                    emoji: '😐',
                    label: 'Neutre',
                    color: Colors.orange,
                  ),
                  moodBox(
                    context: context,
                    emoji: '😞',
                    label: 'Triste',
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
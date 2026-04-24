import 'package:flutter/material.dart';
import '../widgets/mood_card.dart';
import 'operateur_morning_activity_page.dart';

class OperateurDashboardPage extends StatelessWidget {
  final String employeeName;

  const OperateurDashboardPage({
    super.key,
    required this.employeeName,
  });

  void showMood(BuildContext context, String mood) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$employeeName est $mood aujourd’hui'),
      ),
    );
  }

  void goToMorningActivity(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OperateurMorningActivityPage(
          employeeName: employeeName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: Text(employeeName),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              children: [
                const Text(
                  'Comment allez-vous aujourd’hui ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  children: [
                    MoodCard(
                      emoji: '😊',
                      label: 'Positif',
                      onTap: () {
                        showMood(context, 'positif');
                        goToMorningActivity(context);
                      },
                    ),
                    MoodCard(
                      emoji: '😐',
                      label: 'Neutre',
                      onTap: () {
                        showMood(context, 'neutre');
                        goToMorningActivity(context);
                      },
                    ),
                    MoodCard(
                      emoji: '😞',
                      label: 'Triste',
                      onTap: () {
                        showMood(context, 'triste');
                        goToMorningActivity(context);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
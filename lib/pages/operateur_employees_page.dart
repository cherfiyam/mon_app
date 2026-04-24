import 'package:flutter/material.dart';
import '../widgets/employee_card.dart';
import 'operateur_dashboard_page.dart';

class OperateurEmployeesPage extends StatelessWidget {
  const OperateurEmployeesPage({super.key});

  static const List<Map<String, String>> employees = [
    {'name': 'Yamina C.', 'service': 'Assemblage'},
    {'name': 'Ahmed B.', 'service': 'Production'},
    {'name': 'Sarah M.', 'service': 'Contrôle qualité'},
    {'name': 'Mehdi K.', 'service': 'Logistique'},
    {'name': 'Inès T.', 'service': 'Maintenance'},
    {'name': 'Nora D.', 'service': 'Atelier moteur'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Espace Opérateur')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              children: [
                const Text(
                  'Choisissez un employé',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 3;
                    if (constraints.maxWidth < 900) crossAxisCount = 2;
                    if (constraints.maxWidth < 600) crossAxisCount = 1;

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: employees.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 20,
                        childAspectRatio: 1.35,
                      ),
                      itemBuilder: (context, index) {
                        final employee = employees[index];

                        return EmployeeCard(
                          name: employee['name'] ?? '',
                          service: employee['service'] ?? '',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OperateurDashboardPage(
                                  employeeName: employee['name'] ?? '',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
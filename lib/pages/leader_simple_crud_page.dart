import 'package:flutter/material.dart';

class LeaderSimpleCrudPage extends StatefulWidget {
  final String title;
  final String type;
  final IconData icon;
  final Color color;

  const LeaderSimpleCrudPage({
    super.key,
    required this.title,
    required this.type,
    required this.icon,
    required this.color,
  });

  @override
  State<LeaderSimpleCrudPage> createState() => _LeaderSimpleCrudPageState();
}

class _LeaderSimpleCrudPageState extends State<LeaderSimpleCrudPage> {
  final TextEditingController nomController = TextEditingController();

  String createdBy = 'Leader';

  final List<String> creators = [
    'Leader',
    'Manager',
  ];

  final List<Map<String, String>> items = [];

  bool get isLigne => widget.type.toLowerCase().contains('ligne');
  bool get isPoste => widget.type.toLowerCase().contains('poste');

  String get nomLabel {
    if (isLigne) return 'Nom de ligne';
    if (isPoste) return 'Nom du poste';
    return 'Nom';
  }

  void ajouter() {
    if (nomController.text.trim().isEmpty) return;

    setState(() {
      items.add({
        'nom': nomController.text.trim(),
        'createdBy': createdBy,
      });

      nomController.clear();
      createdBy = 'Leader';
    });
  }

  void supprimer(int index) {
    setState(() {
      items.removeAt(index);
    });
  }

  Widget inputNom() {
    return SizedBox(
      width: 280,
      child: TextField(
        controller: nomController,
        decoration: InputDecoration(
          labelText: nomLabel,
          prefixIcon: Icon(
            isLigne ? Icons.factory : Icons.precision_manufacturing,
          ),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget dropdownCreatedBy() {
    return SizedBox(
      width: 280,
      child: DropdownButtonFormField<String>(
        value: createdBy,
        decoration: const InputDecoration(
          labelText: 'Créé par',
          prefixIcon: Icon(Icons.person),
          border: OutlineInputBorder(),
        ),
        items: creators.map((creator) {
          return DropdownMenuItem(
            value: creator,
            child: Text(creator),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            createdBy = value!;
          });
        },
      ),
    );
  }

  @override
  void dispose() {
    nomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String listTitle =
        isLigne ? 'Liste des lignes' : 'Liste des postes';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: widget.color,
                  child: Icon(widget.icon, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.black12),
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  inputNom(),
                  dropdownCreatedBy(),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: ajouter,
                      icon: const Icon(Icons.add),
                      label: Text('Ajouter ${widget.type}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.color,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Text(
              listTitle,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            if (items.isEmpty)
              const Text(
                'Aucun élément ajouté pour le moment.',
                style: TextStyle(color: Colors.black54),
              )
            else
              Column(
                children: List.generate(items.length, (index) {
                  final item = items[index];

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: widget.color,
                        child: Icon(widget.icon, color: Colors.white),
                      ),
                      title: Text(
                        item['nom'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Créé par : ${item['createdBy']}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => supprimer(index),
                      ),
                    ),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }

}
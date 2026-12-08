import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AgentMaitriseEmployesPage extends StatefulWidget {
  const AgentMaitriseEmployesPage({super.key});

  @override
  State<AgentMaitriseEmployesPage> createState() =>
      _AgentMaitriseEmployesPageState();
}

class _AgentMaitriseEmployesPageState extends State<AgentMaitriseEmployesPage> {
  String selectedCategory = 'Opérateurs';
  final TextEditingController rechercheController = TextEditingController();
  String recherche = '';

  bool isLoading = false;
  String? apiError;
  List allUsers = [];

  @override
  void initState() {
    super.initState();
    loadUsersFromApi();
  }

  @override
  void dispose() {
    rechercheController.dispose();
    super.dispose();
  }

  String _roleForCategory(String category) {
    switch (category) {
      case 'Opérateurs':
        return 'OPERATEUR';
      case 'Leaders':
        return 'LEADER';
      case 'Polyvalents':
        return 'POLYVALENT';
      case 'Techniciens':
        return 'TECHNICIEN';
      default:
        return '';
    }
  }

  String _categoryLabelForRole(String role) {
    final upper = role.toUpperCase();
    if (upper.contains('OP')) return 'Opérateurs';
    if (upper.contains('LEAD')) return 'Leaders';
    if (upper.contains('POLY')) return 'Polyvalents';
    if (upper.contains('TECH')) return 'Techniciens';
    return role;
  }

  Future<void> loadUsersFromApi() async {
    setState(() {
      isLoading = true;
      apiError = null;
    });

    try {
      final rawList = await ApiService.getUsers();
      final mapped = [];

      for (final item in rawList) {
        if (item is Map) {
          final map = Map<String, dynamic>.from(item);
          final roleStr = (map['role'] ?? '').toString();
          final usernameStr = (map['username'] ?? '').toString();
          mapped.add({
            'id': map['id'],
            'username': usernameStr,
            'role': roleStr,
            'profil': _categoryLabelForRole(roleStr),
            'poste_id': map['poste_id'],
            'statut': 'Actif',
          });
        }
      }

      if (!mounted) return;
      setState(() {
        allUsers = mapped;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        apiError = e.toString();
        isLoading = false;
      });
    }
  }

  List _usersForCategory(String category) {
    final targetRole = _roleForCategory(category);
    return allUsers.where((u) {
      if (u is! Map) return false;
      final r = (u['role'] ?? '').toString().toUpperCase();
      return r == targetRole || _categoryLabelForRole(r) == category;
    }).toList();
  }

  List get currentList {
    return _usersForCategory(selectedCategory);
  }

  List get listeFiltree {
    final source = currentList;
    if (recherche.trim().isEmpty) {
      return source;
    }

    final texte = recherche.toLowerCase();
    return source.where((item) {
      if (item is! Map) return false;
      return item.values.any((value) {
        return value.toString().toLowerCase().contains(texte);
      });
    }).toList();
  }

  Color get categoryColor {
    switch (selectedCategory) {
      case 'Opérateurs':
        return Colors.blue;
      case 'Leaders':
        return Colors.purple;
      case 'Polyvalents':
        return Colors.teal;
      default:
        return Colors.orange;
    }
  }

  IconData get categoryIcon {
    switch (selectedCategory) {
      case 'Opérateurs':
        return Icons.person;
      case 'Leaders':
        return Icons.groups;
      case 'Polyvalents':
        return Icons.group_work;
      default:
        return Icons.engineering;
    }
  }

  String displayName(Map<String, dynamic> e) {
    final username = (e['username'] ?? '').toString().trim();
    return username.isNotEmpty ? username : 'Utilisateur #${e['id'] ?? ''}';
  }

  String getValue(Map<String, dynamic> e, String key) {
    final val = e[key];
    if (val == null || val.toString().trim().isEmpty) {
      return 'Non défini';
    }
    return val.toString();
  }

  Widget badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget categoryBox({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    final selected = selectedCategory == title;

    return InkWell(
      onTap: () {
        setState(() {
          selectedCategory = title;
          rechercheController.clear();
          recherche = '';
        });
      },
      child: Container(
        width: 240,
        height: 130,
        margin: const EdgeInsets.only(right: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? color : Colors.black12,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: color,
              child: Icon(
                icon,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$count utilisateur(s)',
                    style: const TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget employeeCard(dynamic rawItem) {
    final e = Map<String, dynamic>.from(rawItem as Map);
    final name = displayName(e);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: categoryColor.withOpacity(0.5),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: categoryColor,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('ID : ${getValue(e, "id")}'),
                Text('Rôle : ${getValue(e, "role")}'),
                Text('Poste ID : ${getValue(e, "poste_id")}'),
                Text('Statut : ${getValue(e, "statut")}'),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'info') {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Informations utilisateur'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Identifiant : $name'),
                        Text('ID : ${getValue(e, "id")}'),
                        Text('Rôle : ${getValue(e, "role")}'),
                        Text('Poste ID : ${getValue(e, "poste_id")}'),
                        Text('Statut : ${getValue(e, "statut")}'),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Fermer'),
                      ),
                    ],
                  ),
                );
              } else if (value == 'delete') {
                setState(() {
                  allUsers.remove(rawItem);
                });
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'info',
                child: Row(
                  children: [
                    Icon(Icons.info),
                    SizedBox(width: 10),
                    Text('Informations'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Retirer de la vue'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget selectedListBox() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: categoryColor,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: categoryColor,
                child: Icon(
                  categoryIcon,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  selectedCategory,
                  style: TextStyle(
                    color: categoryColor,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              badge(
                '${listeFiltree.length}',
                categoryColor,
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            )
          else if (apiError != null)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Erreur API : $apiError',
                style: const TextStyle(color: Colors.red),
              ),
            )
          else if (listeFiltree.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Text('Aucun utilisateur trouvé dans cette catégorie'),
            )
          else
            ...listeFiltree.map(employeeCard),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = allUsers.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text('Agent de Maîtrise - Employés'),
        centerTitle: true,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: loadUsersFromApi,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser depuis PostgreSQL',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Employés',
              style: TextStyle(
                color: Colors.red,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total utilisateurs : $total',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: 500,
              child: TextField(
                controller: rechercheController,
                onChanged: (value) {
                  setState(() {
                    recherche = value;
                  });
                },
                decoration: InputDecoration(
                  labelText: 'Rechercher un utilisateur',
                  hintText: 'Identifiant, rôle, poste_id...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: recherche.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            rechercheController.clear();
                            setState(() {
                              recherche = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  categoryBox(
                    title: 'Opérateurs',
                    count: _usersForCategory('Opérateurs').length,
                    icon: Icons.person,
                    color: Colors.blue,
                  ),
                  categoryBox(
                    title: 'Leaders',
                    count: _usersForCategory('Leaders').length,
                    icon: Icons.groups,
                    color: Colors.purple,
                  ),
                  categoryBox(
                    title: 'Polyvalents',
                    count: _usersForCategory('Polyvalents').length,
                    icon: Icons.group_work,
                    color: Colors.teal,
                  ),
                  categoryBox(
                    title: 'Techniciens',
                    count: _usersForCategory('Techniciens').length,
                    icon: Icons.engineering,
                    color: Colors.orange,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            selectedListBox(),
          ],
        ),
      ),
    );
  }
}

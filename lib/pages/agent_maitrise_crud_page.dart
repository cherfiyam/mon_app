import 'package:flutter/material.dart';
import '../app_data.dart';
import '../services/api_service.dart';

class AgentMaitriseCrudPage extends StatefulWidget {
  final String title;
  final String type;
  final IconData icon;
  final Color color;

  const AgentMaitriseCrudPage({
    super.key,
    required this.title,
    required this.type,
    required this.icon,
    required this.color,
  });

  @override
  State<AgentMaitriseCrudPage> createState() => _AgentMaitriseCrudPageState();
}

class _AgentMaitriseCrudPageState extends State<AgentMaitriseCrudPage> {
  final Map<String, TextEditingController> controllers = {};
  final TextEditingController rechercheController = TextEditingController();

  String recherche = '';
  String statut = 'Actif';
  bool isLoadingApi = false;
  String? apiError;
  final List apiItems = [];

  bool get isCompte {
    final t = widget.type.toLowerCase();
    return widget.type == 'Leader' ||
        widget.type == 'Opérateur' ||
        widget.type == 'Polyvalent' ||
        widget.type == 'Technicien' ||
        t.contains('maitrise') ||
        t.contains('maîtrise');
  }

  bool get usesBackendApi =>
      widget.type == 'Ligne' || widget.type == 'Poste' || isCompte;

  String get apiRoleValue {
    final t = widget.type.toLowerCase();
    switch (widget.type) {
      case 'Leader':
        return 'LEADER';
      case 'Opérateur':
        return 'OPERATEUR';
      case 'Polyvalent':
        return 'POLYVALENT';
      case 'Technicien':
        return 'TECHNICIEN';
      default:
        if (t.contains('maitrise') || t.contains('maîtrise')) {
          return 'AGENT_DE_MAITRISE';
        }
        return widget.type.toUpperCase();
    }
  }

  @override
  void initState() {
    super.initState();
    if (usesBackendApi) {
      loadFromApi();
    }
  }

  Future<void> loadFromApi() async {
    setState(() {
      isLoadingApi = true;
      apiError = null;
    });

    try {
      dynamic rawResponse;
      if (widget.type == 'Ligne') {
        rawResponse = await ApiService.getLignes();
      } else if (widget.type == 'Poste') {
        rawResponse = await ApiService.getPostes();
      } else if (isCompte) {
        rawResponse = await ApiService.getUsers(role: apiRoleValue);
      } else {
        rawResponse = [];
      }

      final mapped = [];
      if (rawResponse is List) {
        for (final item in rawResponse) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            if (isCompte) {
              mapped.add({
                'id': map['id'],
                'username': map['username'] ?? '',
                'role': map['role'] ?? apiRoleValue,
                'poste_id': map['poste_id'],
                'statut': 'Actif',
              });
            } else {
              mapped.add({
                'id': map['id'],
                'nom': map['nom'] ?? '',
                'atelier_id': map['atelier_id'],
                'ligne_id': map['ligne_id'],
                'zone': map['atelier_id'] != null
                    ? 'Atelier #${map['atelier_id']}'
                    : '',
                'ligne':
                    map['ligne_id'] != null ? 'Ligne #${map['ligne_id']}' : '',
                'statut': 'Actif',
              });
            }
          }
        }
      }

      if (!mounted) return;
      setState(() {
        apiItems
          ..clear()
          ..addAll(mapped);
        isLoadingApi = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        apiError = e.toString();
        isLoadingApi = false;
      });
    }
  }

  List get data {
    if (usesBackendApi) {
      return apiItems;
    }

    switch (widget.type) {
      case 'Zone':
        return AppData.zones;
      case 'Équipe':
        return AppData.equipes;
      default:
        return [];
    }
  }

  List get dataFiltree {
    final source = data;
    if (recherche.trim().isEmpty) {
      return source;
    }
    final texte = recherche.toLowerCase();
    final resultat = [];
    for (final item in source) {
      if (item is Map) {
        final match = item.values.any(
          (value) => value.toString().toLowerCase().contains(texte),
        );
        if (match) {
          resultat.add(item);
        }
      }
    }
    return resultat;
  }

  List<String> get fields {
    if (isCompte) {
      return ['username', 'password', 'poste_id'];
    }

    switch (widget.type) {
      case 'Zone':
        return ['code', 'nom', 'description', 'responsable'];
      case 'Ligne':
        return ['nom', 'atelier_id'];
      case 'Poste':
        return ['nom', 'ligne_id'];
      case 'Équipe':
        return ['nom', 'horaireDebut', 'horaireFin'];
      default:
        return ['nom'];
    }
  }

  String label(String key) {
    switch (key) {
      case 'username':
        return 'Identifiant (username)';
      case 'password':
        return 'Mot de passe';
      case 'role':
        return 'Rôle';
      case 'poste_id':
        return 'ID Poste (optionnel, ex: 1)';
      case 'nom':
        return 'Nom';
      case 'statut':
        return 'Statut';
      case 'atelier_id':
        return 'ID Atelier (ex: 1)';
      case 'ligne_id':
        return 'ID Ligne (ex: 1)';
      case 'code':
        return 'Code';
      case 'description':
        return 'Description';
      case 'responsable':
        return 'Responsable';
      case 'horaireDebut':
        return 'Heure début';
      case 'horaireFin':
        return 'Heure fin';
      default:
        return key;
    }
  }

  void initControllers() {
    for (final field in fields) {
      controllers.putIfAbsent(field, () => TextEditingController());
    }
  }

  void clearControllers() {
    for (final c in controllers.values) {
      c.clear();
    }
    statut = 'Actif';
  }

  Widget badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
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

  Widget inputField(String field) {
    final isPassword = field == 'password';
    return SizedBox(
      width: 280,
      child: TextField(
        controller: controllers[field],
        obscureText: isPassword,
        decoration: InputDecoration(
          labelText: label(field),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  void openForm({Map<String, dynamic>? item, int? index}) {
    initControllers();

    if (item != null) {
      for (final field in fields) {
        if (field != 'password') {
          controllers[field]!.text = (item[field] ?? '').toString();
        } else {
          controllers[field]!.text = '';
        }
      }
      statut = (item['statut'] ?? 'Actif').toString();
    } else {
      clearControllers();
    }

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                item == null
                    ? 'Ajouter ${widget.type}'
                    : 'Modifier ${widget.type}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 650,
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      ...fields.map(inputField),
                      SizedBox(
                        width: 280,
                        child: DropdownButtonFormField<String>(
                          value: statut,
                          decoration: const InputDecoration(
                            labelText: 'Statut',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                                value: 'Actif', child: Text('Actif')),
                            DropdownMenuItem(
                                value: 'Inactif', child: Text('Inactif')),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() {
                                statut = v;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Enregistrer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.color,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (usesBackendApi && item == null) {
                      var ok = false;

                      if (widget.type == 'Ligne') {
                        final nomSaisi = controllers['nom']?.text.trim() ?? '';
                        final atelierId = int.tryParse(
                              controllers['atelier_id']?.text.trim() ?? '',
                            ) ??
                            1;
                        ok = await ApiService.creerLigne(
                          nom: nomSaisi,
                          atelierId: atelierId,
                        );
                      } else if (widget.type == 'Poste') {
                        final nomSaisi = controllers['nom']?.text.trim() ?? '';
                        final ligneId = int.tryParse(
                              controllers['ligne_id']?.text.trim() ?? '',
                            ) ??
                            1;
                        ok = await ApiService.creerPoste(
                          nom: nomSaisi,
                          ligneId: ligneId,
                        );
                      } else if (isCompte) {
                        final username =
                            controllers['username']?.text.trim() ?? '';
                        final password =
                            controllers['password']?.text.trim() ?? '';
                        final posteText =
                            controllers['poste_id']?.text.trim() ?? '';
                        final posteId =
                            posteText.isEmpty ? null : int.tryParse(posteText);

                        ok = await ApiService.creerUser(
                          username: username,
                          password: password,
                          role: apiRoleValue,
                          posteId: posteId,
                        );
                      }

                      if (!context.mounted) return;
                      Navigator.pop(context);

                      if (ok) {
                        await loadFromApi();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Erreur enregistrement dans PostgreSQL'),
                          ),
                        );
                      }
                      return;
                    }

                    final newItem = <String, dynamic>{};
                    for (final field in fields) {
                      newItem[field] = controllers[field]!.text.trim();
                    }
                    newItem['statut'] = statut;

                    setState(() {
                      if (item == null) {
                        data.add(newItem);
                      } else if (index != null) {
                        data[index] = newItem;
                      }
                    });

                    Navigator.pop(context);
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void deleteItem(int index) {
    setState(() {
      data.removeAt(index);
    });
  }

  void duplicateItem(int index) {
    final copy = Map<String, dynamic>.from(data[index] as Map);
    if (copy.containsKey('nom')) {
      copy['nom'] = '${copy['nom']} copie';
    }
    if (copy.containsKey('username')) {
      copy['username'] = '${copy['username']}_copy';
    }
    setState(() {
      data.insert(index + 1, copy);
    });
  }

  List<String> tableColumns() {
    if (isCompte) {
      return ['username', 'role', 'poste_id', 'statut'];
    }
    return ['nom', 'statut'];
  }

  Widget dataTable() {
    if (isLoadingApi) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (apiError != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text('Erreur API : $apiError'),
      );
    }

    final columns = tableColumns();
    final rowsList = dataFiltree;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(22),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            ...columns.map((c) => DataColumn(label: Text(label(c)))),
            const DataColumn(label: Text('Action')),
          ],
          rows: List.generate(rowsList.length, (index) {
            final item = Map<String, dynamic>.from(rowsList[index] as Map);
            final vraiIndex = data.indexOf(rowsList[index]);

            return DataRow(
              cells: [
                ...columns.map((c) {
                  final value = (item[c] ?? '').toString();
                  if (c == 'statut') {
                    return DataCell(
                      badge(
                        value,
                        value == 'Actif' ? Colors.green : Colors.red,
                      ),
                    );
                  }
                  return DataCell(Text(value));
                }),
                DataCell(
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Modifier'),
                        onTap: () => openForm(item: item, index: vraiIndex),
                      ),
                      PopupMenuItem(
                        child: const Text('Dupliquer'),
                        onTap: () => duplicateItem(vraiIndex),
                      ),
                      PopupMenuItem(
                        child: const Text('Supprimer'),
                        onTap: () => deleteItem(vraiIndex),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    rechercheController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    initControllers();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        actions: usesBackendApi
            ? [
                IconButton(
                  onPressed: loadFromApi,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Actualiser depuis PostgreSQL',
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 20),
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
                  labelText: 'Rechercher',
                  hintText: 'Nom, statut...',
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
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => openForm(),
              icon: const Icon(Icons.add),
              label: Text('Ajouter ${widget.type}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.color,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 25),
            dataTable(),
          ],
        ),
      ),
    );
  }
}

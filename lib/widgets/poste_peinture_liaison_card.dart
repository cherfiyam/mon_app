import 'package:flutter/material.dart';
import '../api_service.dart';

class PostePeintureLiaisonCard extends StatefulWidget {
  final int posteId;
  final String posteNom;

  const PostePeintureLiaisonCard({
    super.key,
    required this.posteId,
    required this.posteNom,
  });

  @override
  State<PostePeintureLiaisonCard> createState() =>
      _PostePeintureLiaisonCardState();
}

class _PostePeintureLiaisonCardState extends State<PostePeintureLiaisonCard> {
  bool isLoading = true;
  String? errorMessage;

  List> operateursPoste = [];
  List> tousOperateurs = [];
  List> checklistsPoste = [];
  List> toutesChecklists = [];

  @override
  void initState() {
    super.initState();
    chargerLiaisons();
  }

  Future<void> chargerLiaisons() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final opsPosteRaw = await ApiService.getOperatorsByPoste(widget.posteId);
      final checksPosteRaw =
          await ApiService.getChecklistsByPoste(widget.posteId);
      final tousOpsRaw = await ApiService.getUsers(role: 'OPERATEUR');

      final parsedOpsPoste = >[];
      for (final u in opsPosteRaw) {
        if (u is Map) {
          parsedOpsPoste.add(Map<String, dynamic>.from(u));
        }
      }

      final parsedChecksPoste = >[];
      for (final c in checksPosteRaw) {
        if (c is Map) {
          parsedChecksPoste.add(Map<String, dynamic>.from(c));
        }
      }

      final parsedTousOps = >[];
      for (final u in tousOpsRaw) {
        if (u is Map) {
          parsedTousOps.add(Map<String, dynamic>.from(u));
        }
      }

      // Fusionne les checklists du poste et celles déjà chargées sans doublon
      final mergedChecklists = <int, Map<String, dynamic>>{};
      for (final c in toutesChecklists) {
        final id = c['id'];
        if (id is int) mergedChecklists[id] = c;
      }
      for (final c in parsedChecksPoste) {
        final id = c['id'];
        if (id is int) mergedChecklists[id] = c;
      }

      if (!mounted) return;
      setState(() {
        operateursPoste = parsedOpsPoste;
        checklistsPoste = parsedChecksPoste;
        tousOperateurs = parsedTousOps;
        toutesChecklists = mergedChecklists.values.toList();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _ouvrirDialogueAffecterOperateur() async {
    int? selectedUserId =
        tousOperateurs.isNotEmpty ? tousOperateurs.first['id'] as int? : null;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Affecter un opérateur à ${widget.posteNom}'),
              content: tousOperateurs.isEmpty
                  ? const Text('Aucun opérateur disponible.')
                  : DropdownButtonFormField<int>(
                      value: selectedUserId,
                      decoration: const InputDecoration(
                        labelText: 'Opérateur',
                        border: OutlineInputBorder(),
                      ),
                      items: tousOperateurs.map((u) {
                        final id = u['id'] as int;
                        final name =
                            (u['username'] ?? 'Opérateur #$id').toString();
                        return DropdownMenuItem<int>(
                          value: id,
                          child: Text(
                            '$name (Poste actuel: ${u['poste_id'] ?? 'Aucun'})',
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setDialogState(() => selectedUserId = val);
                      },
                    ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: selectedUserId == null
                      ? null
                      : () async {
                          final ok = await ApiService.affecterOperateurAuPoste(
                            userId: selectedUserId!,
                            posteId: widget.posteId,
                          );
                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);
                          if (ok) {
                            await chargerLiaisons();
                          } else if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Échec de l\'affectation opérateur'),
                              ),
                            );
                          }
                        },
                  child: const Text('Valider'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _ouvrirDialogueLierChecklist() async {
    int? selectedChecklistId = toutesChecklists.isNotEmpty
        ? toutesChecklists.first['id'] as int?
        : null;
    final TextEditingController checklistIdController = TextEditingController(
      text: selectedChecklistId?.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text('Lier une checklist à ${widget.posteNom}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (toutesChecklists.isNotEmpty) ...[
                    DropdownButtonFormField<int>(
                      value: selectedChecklistId,
                      decoration: const InputDecoration(
                        labelText: 'Checklist existante',
                        border: OutlineInputBorder(),
                      ),
                      items: toutesChecklists.map((c) {
                        final id = c['id'] as int;
                        final titre =
                            (c['titre'] ?? c['nom'] ?? 'Checklist #$id')
                                .toString();
                        return DropdownMenuItem<int>(
                          value: id,
                          child: Text('$titre (#$id)'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setDialogState(() {
                          selectedChecklistId = val;
                          if (val != null) {
                            checklistIdController.text = val.toString();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: checklistIdController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'ID de la checklist (ex: 1)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final parsedId = int.tryParse(
                      checklistIdController.text.trim(),
                    );
                    if (parsedId == null) return;

                    final ok = await ApiService.lierChecklistAuPoste(
                      checklistId: parsedId,
                      posteId: widget.posteId,
                    );
                    if (!ctx.mounted) return;
                    Navigator.pop(ctx);
                    if (ok) {
                      await chargerLiaisons();
                    } else if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Échec de la liaison checklist'),
                        ),
                      );
                    }
                  },
                  child: const Text('Valider'),
                ),
              ],
            );
          },
        );
      },
    );

    checklistIdController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
                ? Text(
                    'Erreur : $errorMessage',
                    style: const TextStyle(color: Colors.red),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${widget.posteNom} (ID #${widget.posteId})',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: chargerLiaisons,
                            icon: const Icon(Icons.refresh),
                            tooltip: 'Actualiser',
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Opérateurs affectés',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _ouvrirDialogueAffecterOperateur,
                            icon: const Icon(Icons.person_add),
                            label: const Text('Affecter'),
                          ),
                        ],
                      ),
                      if (operateursPoste.isEmpty)
                        const Text('Aucun opérateur relié à ce poste.')
                      else
                        ...operateursPoste.map(
                          (u) => ListTile(
                            dense: true,
                            leading:
                                const Icon(Icons.person, color: Colors.blue),
                            title: Text((u['username'] ?? '').toString()),
                            subtitle:
                                Text('ID #${u['id']} • Rôle: ${u['role']}'),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Checklists du poste',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _ouvrirDialogueLierChecklist,
                            icon: const Icon(Icons.playlist_add_check),
                            label: const Text('Lier checklist'),
                          ),
                        ],
                      ),
                      if (checklistsPoste.isEmpty)
                        const Text('Aucune checklist reliée à ce poste.')
                      else
                        ...checklistsPoste.map(
                          (c) => ListTile(
                            dense: true,
                            leading: const Icon(
                              Icons.checklist,
                              color: Colors.purple,
                            ),
                            title: Text(
                              (c['titre'] ?? c['nom'] ?? 'Checklist #${c['id']}')
                                  .toString(),
                            ),
                            subtitle: Text('ID #${c['id']}'),
                          ),
                        ),
                    ],
                  ),
      ),
    );
  }
}
import '../app_data.dart';
import 'login_page.dart';
import 'operateur_checklists_page.dart';
import 'operateur_verification_machines_page.dart';
import 'package:flutter/material.dart';


class OperateurAccueilPage extends StatelessWidget {
  const OperateurAccueilPage({super.key});

  static const Color _rouge = Color(0xFFD71920);
  static const Color _texte = Color(0xFF202124);
  static const Color _gris = Color(0xFF636E72);

  void _selectionnerHumeur(BuildContext context, String humeur) {
    AppData.humeurSelectionnee = humeur;
    AppData.moods[AppData.matriculeOperateurConnecte] = humeur;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const OperateurVerificationMachinesPage(),
      ),
    );
  }

  Future<void> _seDeconnecter(BuildContext context) async {
    final bool? confirmer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text(
          'Voulez-vous vraiment vous déconnecter ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ANNULER'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('SE DÉCONNECTER'),
          ),
        ],
      ),
    );

    if (confirmer != true || !context.mounted) return;

    AppData.fermerSessionOperateur();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (context) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String prenom = AppData.prenomOperateurConnecte;
    final String nom = AppData.nomOperateurConnecte;
    final String nomComplet = '$prenom $nom'.trim();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Espace opérateur',
          style: TextStyle(
            fontWeight: FontWeight.w800,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _texte,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: () => _seDeconnecter(context),
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool compact = constraints.maxWidth < 720;

            return SingleChildScrollView(
              padding: EdgeInsets.all(
                compact ? 12 : 18,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1180,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,
                    children: [
                      _BandeauOperateur(
                        nomComplet: nomComplet,
                        compact: compact,
                      ),
                      SizedBox(
                        height: compact ? 12 : 16,
                      ),
                      _QuestionHumeur(
                        compact: compact,
                        onSelection: (humeur) =>
                            _selectionnerHumeur(
                          context,
                          humeur,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BandeauOperateur extends StatelessWidget {
  final String nomComplet;
  final bool compact;

  const _BandeauOperateur({
    required this.nomComplet,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final Widget identite = Row(
      children: [
        Container(
          width: compact ? 48 : 58,
          height: compact ? 48 : 58,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.17),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.person_rounded,
            color: Colors.white,
            size: compact ? 29 : 35,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Bonjour',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              Text(
                nomComplet.isEmpty
                    ? 'Opérateur'
                    : nomComplet,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 20 : 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'Matricule : '
                '${AppData.matriculeOperateurConnecte}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final Widget informations = Wrap(
      alignment: compact
          ? WrapAlignment.start
          : WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        _InfoCompacte(
          icone: Icons.factory_outlined,
          titre: 'Atelier',
          valeur: AppData.atelierOperateurConnecte,
        ),
        _InfoCompacte(
          icone: Icons.account_tree_outlined,
          titre: 'Ligne',
          valeur: AppData.ligneOperateurConnecte,
        ),
        _InfoCompacte(
          icone:
              Icons.precision_manufacturing_outlined,
          titre: 'Poste',
          valeur: AppData.posteOperateurConnecte,
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(
        compact ? 15 : 18,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD71920),
            Color(0xFF9B1117),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD71920)
                .withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: compact
          ? Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                identite,
                const SizedBox(height: 13),
                informations,
              ],
            )
          : Row(
              children: [
                SizedBox(
                  width: 310,
                  child: identite,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: informations,
                ),
              ],
            ),
    );
  }
}

class _InfoCompacte extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String valeur;

  const _InfoCompacte({
    required this.icone,
    required this.titre,
    required this.valeur,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minWidth: 178,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withOpacity(0.20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icone,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
                Text(
                  valeur.isEmpty
                      ? 'Non renseigné'
                      : valeur,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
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

class _QuestionHumeur extends StatelessWidget {
  final bool compact;
  final ValueChanged<String> onSelection;

  const _QuestionHumeur({
    required this.compact,
    required this.onSelection,
  });

  @override
  Widget build(BuildContext context) {
    const List<_HumeurOption> options = [
      _HumeurOption(
        '😀',
        'Content',
        Color(0xFF1B8A3E),
      ),
      _HumeurOption(
        '😐',
        'Neutre',
        Color(0xFFEF8B00),
      ),
      _HumeurOption(
        '😢',
        'Triste',
        Color(0xFFC62828),
      ),
    ];

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: compact ? 430 : 500,
      ),
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 34,
        compact ? 28 : 38,
        compact ? 16 : 34,
        compact ? 28 : 38,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E6EA),
        ),
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Text(
            'Comment allez-vous aujourd’hui ?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 30 : 44,
              height: 1.10,
              fontWeight: FontWeight.w900,
              color: OperateurAccueilPage._texte,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Sélectionnez votre humeur pour ouvrir '
            'vos checklists.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 15 : 18,
              color: OperateurAccueilPage._gris,
            ),
          ),
          SizedBox(
            height: compact ? 28 : 42,
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final bool horizontal =
                  constraints.maxWidth >= 650;

              final double spacing =
                  compact ? 12 : 18;

              final double width = horizontal
                  ? (constraints.maxWidth -
                          spacing * 2) /
                      3
                  : constraints.maxWidth;

              return Wrap(
                alignment: WrapAlignment.center,
                spacing: spacing,
                runSpacing: spacing,
                children: options
                    .map(
                      (option) => SizedBox(
                        width: width,
                        child: _HumeurCard(
                          option: option,
                          onTap: () => onSelection(
                            option.titre,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HumeurOption {
  final String emoji;
  final String titre;
  final Color couleur;

  const _HumeurOption(
    this.emoji,
    this.titre,
    this.couleur,
  );
}

class _HumeurCard extends StatelessWidget {
  final _HumeurOption option;
  final VoidCallback onTap;

  const _HumeurCard({
    required this.option,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: option.couleur.withOpacity(0.055),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 190,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 22,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: option.couleur.withOpacity(0.42),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Text(
                option.emoji,
                style: const TextStyle(
                  fontSize: 88,
                  height: 1,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                option.titre,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: option.couleur,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
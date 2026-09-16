class AppData {
  // =========================
  // SESSION OPÉRATEUR
  // =========================
  static String posteSelectionne = '';
  static String matriculeOperateurConnecte = '';
  static String nomOperateurConnecte = '';
  static String prenomOperateurConnecte = '';
  static String atelierOperateurConnecte = '';
  static String ligneOperateurConnecte = '';
  static String posteOperateurConnecte = '';
  static String conditionMachineSelectionnee = '';
  static String humeurSelectionnee = '';
  static String prisePosteSelectionnee = '';

  static final Map<String, String> prisePostes = {};
  static final List<Map<String, dynamic>> historiquePrisesPoste = [];

  // =========================
  // RÉSULTATS ET FEUILLES DE RÉUNION MATINALE
  // =========================

  // Anciennes saisies de résultats conservées pour compatibilité.
  static final List<Map<String, dynamic>> resultatsVeille = [];

  // Cette liste contient les feuilles créées par l'Agent de maîtrise.
  // Une feuille ajoutée ici est immédiatement visible par le Leader.
  static final List<Map<String, dynamic>> reunionsMatinales = [];

  // Widgets personnalisés propres à chaque profil Leader.
  static final Map<String, List<Map<String, dynamic>>>
      widgetsLeaderParProfil = {};

  static int compteurResultatVeille = 0;
  static int compteurReunionMatinale = 0;

  static const String statutEnAttenteLeader =
      'En attente du Leader';
  static const String statutEnCours = 'En cours';
  static const String statutTerminee = 'Terminée';
  static const String statutArchivee = 'Archivée';

  // =========================
  // GESTION DES DÉFAUTS
  // =========================

  static int compteurDefaut = 0;

  static final List<Map<String, dynamic>> defauts = [];

  // =========================
  // EVOLUTION DES PROFILS EMPLOYES
  // =========================

  static final Map<String, List<String>> evolutionProfils = {

    // Un opérateur peut évoluer
    'Opérateur': [
      'Polyvalent',
      'Leader',
    ],

    // Un polyvalent peut revenir opérateur
    // ou évoluer vers leader
    'Polyvalent': [
      'Opérateur',
      'Leader',
    ],

    // Un technicien peut évoluer vers leader
    'Technicien': [
      'Leader',
    ],

    // Un leader peut évoluer vers agent de maîtrise
    'Leader': [
      'Agent de maîtrise',
    ],

    // Agent de maîtrise vers manager
    'Agent de maîtrise': [
      'Manager',
    ],

    // Le manager est le niveau final
    'Manager': [],
  };

  // Valeurs possibles pour le statut d’un défaut
  static final List<String> statutsDefaut = [
    'Ouvert',
    'Pris en charge',
    'En cours de correction',
    'Corrigé',
    'Clôturé',
  ];

  // Valeurs possibles pour la priorité
  static final List<String> prioritesDefaut = [
    'Faible',
    'Moyenne',
    'Urgente',
  ];

  // Services ou profils auxquels un défaut peut être affecté
  static final List<String> responsablesDefaut = [
    'Leader',
    'Agent de maîtrise',
    'Maintenance',
    'Technicien',
    'Qualité',
  ];

  static final List<Map<String, dynamic>> historiqueChecklists = [];

  static int compteurChecklist = 0;

  // =========================
  // ADMINISTRATEURS
  // =========================

  static final List<Map<String, dynamic>> administrateurs = [
    {
      'identifiant': 'ADMIN001',
      'motDePasse': 'admin123',
      'nom': 'Cherfi',
      'prenom': 'Yamina',
      'statut': 'Actif',
    },
  ];

  static List<Map<String, dynamic>> machines = [
    {
      'nom': 'Machine Soudure 1',
      'zone': 'Zone A',
      'ligne': 'Ligne 1',
      'poste': 'Poste 1',
      'photo': '',
      'conditions': [
        {
          'numero': '1',
          'point': 'Vérifier la pression',
          'methode': 'Contrôle visuel',
          'reference': 'Pression correcte',
          'photo': '',
          'commentaire': '',
        },
      ],
    },
    {
      'nom': 'Machine Peinture 1',
      'zone': 'Zone B',
      'ligne': 'Ligne 2',
      'poste': 'Poste 2',
      'photo': '',
      'conditions': [
        {
          'numero': '1',
          'point': 'Vérifier la propreté',
          'methode': 'Contrôle visuel',
          'reference': 'Aucune saleté visible',
          'photo': '',
          'commentaire': '',
        },
      ],
    },
  ];

  static final List<Map<String, dynamic>> profilsPersonnalises = [];
  static final List<Map<String, dynamic>> anomalies = [];
  static final List<String> profilsDynamiques = [];

  static final List<Map<String, dynamic>> checklistsDynamiques = [];

  static final List<Map<String, dynamic>> anomaliesProduction = [
    {
      'date': '07/08/2025',
      'ligne': 'Soudure',
      'modele': 'X82',
      'poste': 'Robot 1',
      'probleme': 'Fuite air',
      'commentaire': 'Raccord desserré',
      'action': 'Changer le raccord',
      'priorite': 'Urgent',
      'statut': 'Ouvert',
      'declarePar': 'Opérateur',
      'service': 'Maintenance',
    },
    {
      'date': '07/08/2025',
      'ligne': 'Peinture',
      'modele': 'P1000',
      'poste': 'Presse 1000T',
      'probleme': 'Pression élevée',
      'commentaire': 'Pression supérieure à la limite',
      'action': 'Contrôle maintenance',
      'priorite': 'Moyenne',
      'statut': 'En cours',
      'declarePar': 'Opérateur',
      'service': 'Maintenance',
    },
  ];

  static final Map<String, String> moods = {};
  static final List<Map<String, dynamic>> managerReports = [];
  static final Map<String, bool> checklistDone = {};

  // =========================
  // GESTION DES COMPTES
  // =========================

  static final List<Map<String, dynamic>> operateurs = [
    {
      'matricule': 'OP001',
      'motDePasse': '1234',
      'nom': 'Dupont',
      'prenom': 'Jean',
      'atelier': 'Production',
      'ligne': 'Soudure',
      'poste': 'Robot 1',
      'statut': 'Actif',
    },
    {
      'matricule': 'OP002',
      'motDePasse': '1234',
      'nom': 'Martin',
      'prenom': 'Sophie',
      'atelier': 'Peinture',
      'ligne': 'Presse 1000T',
      'poste': 'Presse 1000T',
      'statut': 'Actif',
    },
    {
      'matricule': 'OP003',
      'motDePasse': '1234',
      'nom': 'Martin',
      'prenom': 'lana',
      'atelier': 'Peinture',
      'ligne': 'Presse 1000T',
      'poste': 'Presse 1000T',
      'statut': 'Actif',
    },
    {
      'matricule': 'OP004',
      'motDePasse': '1234',
      'nom': 'mina',
      'prenom': 'mina',
      'atelier': 'Peinture',
      'ligne': 'Presse 1000T',
      'poste': 'Presse 1000T',
      'statut': 'Actif',
    },
    {
      'matricule': 'OP005',
      'motDePasse': '1234',
      'nom': 'lucas',
      'prenom': 'luca',
      'atelier': 'Peinture',
      'ligne': 'Presse 1000T',
      'poste': 'Presse 1000T',
      'statut': 'Actif',
    },
    {
      'matricule': 'OP006',
      'motDePasse': '1234',
      'nom': 'Martin',
      'prenom': 'clémant',
      'atelier': 'Peinture',
      'ligne': 'Presse 1000T',
      'poste': 'Presse 1000T',
      'statut': 'Actif',
    },
    {
      'matricule': 'OP007',
      'motDePasse': '1234',
      'nom': 'Aya',
      'prenom': 'Sophi',
      'atelier': 'Peinture',
      'ligne': 'Presse 1000T',
      'poste': 'Presse 1000T',
      'statut': 'Actif',
    },
    {
      'matricule': 'OP008',
      'motDePasse': '1234',
      'nom': 'neyla',
      'prenom': 'niya',
      'atelier': 'Peinture',
      'ligne': 'Presse 1000T',
      'poste': 'Presse 1000T',
      'statut': 'Actif',
    },
  ];

  static final List<Map<String, dynamic>> leaders = [
    {
      'matricule': 'LE001',
      'nom': 'Soudure',
      'prenom': 'Leader',
      'zone': 'Production',
      'ligne': 'Soudure',
      'equipe': 'Matin',
      'telephone': '',
      'statut': 'Actif',
    },
    {
      'matricule': 'LE002',
      'nom': 'Peinture',
      'prenom': 'Leader',
      'zone': 'Peinture',
      'ligne': 'Presse 1000T',
      'equipe': 'Matin',
      'telephone': '',
      'statut': 'Actif',
    },
  ];

  static final List<Map<String, dynamic>> polyvalents = [
    {
      'matricule': 'PO001',
      'nom': 'Polyvalent',
      'prenom': 'Sami',
      'zone': 'Production',
      'lignePrincipale': 'Soudure',
      'postesMaitrises': 'Robot 1, Robot 2',
      'equipe': 'Matin',
      'statut': 'Actif',
    },
  ];

  static final List<Map<String, dynamic>> techniciens = [
    {
      'matricule': 'TE001',
      'nom': 'Hugo',
      'prenom': '',
      'zone': 'Peinture',
      'specialite': 'Maintenance peinture',
      'equipe': 'Matin',
      'statut': 'Actif',
    },
  ];

  // =========================
  // CONFIGURATION
  // =========================

  static final List<Map<String, dynamic>> organisationSoudure = [
    {
      'ligne': 'Ligne E CDC 316',
      'poste': 'Leader',
      'operateur': 'ALLART Damien',
      'organisation': 'Mission équipe',
      'epi': 'OK',
      'horaire': 'OK',
    },
    {
      'ligne': 'Ligne E CDC 316',
      'poste': 'Poste 1',
      'operateur': 'MONDOT Quentin',
      'organisation': '-',
      'epi': 'OK',
      'horaire': 'OK',
    },
  ];

  static final List<Map<String, dynamic>> zones = [
    {
      'nom': 'Assemblage',
      'code': 'Z-AS',
      'description': 'Zone assemblage',
      'responsable': 'Responsable assemblage',
      'statut': 'Actif',
    },
    {
      'nom': 'Contrôle qualité',
      'code': 'Z-CQ',
      'description': 'Zone contrôle qualité',
      'responsable': 'Responsable qualité',
      'statut': 'Actif',
    },
    {
      'nom': 'Soudure',
      'code': 'Z-SO',
      'description': 'Zone soudure',
      'responsable': 'Leader soudure',
      'statut': 'Actif',
    },
    {
      'nom': 'Peinture',
      'code': 'Z-PE',
      'description': 'Zone peinture',
      'responsable': 'Leader peinture',
      'statut': 'Actif',
    },
  ];

  static final List<Map<String, dynamic>> lignes = [
    {
      'nom': 'Ligne E CDC 316',
      'code': 'L-ECDC316',
      'zone': 'Assemblage',
      'equipeDefaut': 'Matin',
      'nombrePostes': '4',
      'description': 'Ligne assemblage E CDC 316',
      'statut': 'Actif',
    },
    {
      'nom': 'Ligne A',
      'code': 'L-A',
      'zone': 'Soudure',
      'equipeDefaut': 'Matin',
      'nombrePostes': '4',
      'description': 'Ligne soudure A',
      'statut': 'Actif',
    },
    {
      'nom': 'Ligne B',
      'code': 'L-B',
      'zone': 'Peinture',
      'equipeDefaut': 'Matin',
      'nombrePostes': '3',
      'description': 'Ligne peinture B',
      'statut': 'Actif',
    },
  ];

  static final List<Map<String, dynamic>> postes = [
    {
      'nom': 'Leader',
      'ligne': 'Ligne A',
      'zone': 'Soudure',
      'typePoste': 'Encadrement',
      'description': 'Poste leader',
      'epiObligatoire': 'Oui',
      'statut': 'Actif',
    },
    {
      'nom': 'Poste 1',
      'ligne': 'Ligne A',
      'zone': 'Soudure',
      'typePoste': 'Production',
      'description': 'Poste production 1',
      'epiObligatoire': 'Oui',
      'statut': 'Actif',
    },
    {
      'nom': 'Poste 2',
      'ligne': 'Ligne A',
      'zone': 'Soudure',
      'typePoste': 'Production',
      'description': 'Poste production 2',
      'epiObligatoire': 'Oui',
      'statut': 'Actif',
    },
    {
      'nom': 'Presse 1000T',
      'ligne': 'Ligne B',
      'zone': 'Peinture',
      'typePoste': 'Machine',
      'description': 'Presse peinture 1000T',
      'epiObligatoire': 'Oui',
      'statut': 'Actif',
    },
  ];

  static final List<Map<String, dynamic>> equipes = [
    {
      'nom': 'Matin',
      'horaireDebut': '05:00',
      'horaireFin': '13:00',
      'description': 'Équipe du matin',
      'statut': 'Actif',
    },
    {
      'nom': 'Après-midi',
      'horaireDebut': '13:00',
      'horaireFin': '21:00',
      'description': 'Équipe après-midi',
      'statut': 'Actif',
    },
    {
      'nom': 'Nuit',
      'horaireDebut': '21:00',
      'horaireFin': '05:00',
      'description': 'Équipe de nuit',
      'statut': 'Actif',
    },
  ];

  // ==========================================================
  // CHECKLISTS LIÉES AUTOMATIQUEMENT À CHAQUE POSTE
  // Clé : atelier|ligne|poste
  // ==========================================================

  static final Map<String, List<Map<String, dynamic>>> checklistsParPoste = {
    'Production|Soudure|Robot 1': [
      {
        'id': 'CHK-SOU-R1-DEM',
        'titre': 'Démarrage robotisé',
        'description':
            'Contrôles à effectuer avant le démarrage du robot.',
        'points': [
          'Allumer l’éclairage de la ligne',
          'Ouvrir la vanne d’air',
          'Mettre sous tension l’aspiration',
          'Mettre sous tension les générateurs',
          'Vérifier le programme robot',
        ],
      },
      {
        'id': 'CHK-SOU-R1-MOY',
        'titre': 'Moyen de soudage',
        'description':
            'Vérification du moyen et des sécurités de soudage.',
        'points': [
          'Contrôler le moyen de soudage',
          'Vérifier le gabarit',
          'Vérifier les fuites d’air',
          'Contrôler la commande bimanuelle',
          'Vérifier le cycle de bridage',
        ],
      },
    ],
    'Peinture|Presse 1000T|Presse 1000T': [
      {
        'id': 'CHK-PEI-P1000-SEC',
        'titre': 'Sécurité',
        'description':
            'Contrôles de sécurité et des EPI.',
        'points': [
          'Vérifier le port des EPI',
          'Vérifier les lunettes',
          'Vérifier les gants',
        ],
      },
      {
        'id': 'CHK-PEI-P1000-MAC',
        'titre': 'Machine',
        'description':
            'Contrôles avant démarrage de la presse.',
        'points': [
          'Vérifier le démarrage machine',
          'Vérifier la pression d’air',
          'Vérifier les buses',
        ],
      },
      {
        'id': 'CHK-PEI-P1000-MAT',
        'titre': 'Matière',
        'description':
            'Contrôles de la matière nécessaire à la production.',
        'points': [
          'Vérifier la disponibilité peinture',
          'Vérifier la référence matière',
          'Vérifier la quantité disponible',
        ],
      },
    ],
  };

  static String get clePosteOperateur =>
      '$atelierOperateurConnecte|$ligneOperateurConnecte|$posteOperateurConnecte';

  static List<Map<String, dynamic>> get checklistsOperateurConnecte {
    final List<Map<String, dynamic>> source =
        checklistsParPoste[clePosteOperateur] ?? const [];

    return source
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static void ouvrirSessionOperateur(
      Map<String, dynamic> operateur) {
    matriculeOperateurConnecte =
        (operateur['matricule'] ?? '').toString();

    nomOperateurConnecte =
        (operateur['nom'] ?? '').toString();

    prenomOperateurConnecte =
        (operateur['prenom'] ?? '').toString();

    atelierOperateurConnecte =
        (operateur['atelier'] ?? '').toString();

    ligneOperateurConnecte =
        (operateur['ligne'] ?? '').toString();

    posteOperateurConnecte =
        (operateur['poste'] ?? '').toString();

    posteSelectionne = posteOperateurConnecte;
    humeurSelectionnee = '';
  }

  static void fermerSessionOperateur() {
    matriculeOperateurConnecte = '';
    nomOperateurConnecte = '';
    prenomOperateurConnecte = '';
    atelierOperateurConnecte = '';
    ligneOperateurConnecte = '';
    posteOperateurConnecte = '';
    posteSelectionne = '';
    humeurSelectionnee = '';
  }

  static final List<Map<String, dynamic>> incidents = [];
  static final List<Map<String, dynamic>> postesChecklists = [];
  static final List<Map<String, dynamic>> audits = [];

  static final List<String> zonesUsine = [
    'Production',
    'Qualité',
    'Maintenance',
    'Logistique',
    'Expédition',
    'Réception',
    'Soudure',
    'Peinture',
    'Assemblage',
  ];

  static final List<Map<String, dynamic>> postesZones = [];

  // ==========================================================
  // GESTION DES FEUILLES DE RÉUNION MATINALE
  // ==========================================================

  static String _deuxChiffres(int valeur) {
    return valeur.toString().padLeft(2, '0');
  }

  static String formaterDateReunion(DateTime date) {
    return '${_deuxChiffres(date.day)}/'
        '${_deuxChiffres(date.month)}/'
        '${date.year}';
  }

  static String formaterHeureReunion(DateTime date) {
    return '${_deuxChiffres(date.hour)}:'
        '${_deuxChiffres(date.minute)}';
  }

  static String genererNumeroReunion(DateTime date) {
    final numero =
        compteurReunionMatinale.toString().padLeft(6, '0');

    return 'RM-${date.year}-$numero';
  }

  /// Crée une feuille et la rend immédiatement disponible côté Leader.
  static Map<String, dynamic> creerFeuilleReunion({
    required String atelier,
    required String ligne,
    required String equipe,
    required double objectif,
    required double production,
    required double quantite,
    required double qualite,
    required String commentaireAgent,
    String agentMaitrise = 'Agent de maîtrise',
  }) {
    final maintenant = DateTime.now();

    compteurResultatVeille++;
    compteurReunionMatinale++;

    final resultat = <String, dynamic>{
      'id': compteurResultatVeille,
      'date': formaterDateReunion(maintenant),
      'heure': formaterHeureReunion(maintenant),
      'atelier': atelier,
      'ligne': ligne,
      'equipe': equipe,
      'objectif': objectif,
      'production': production,
      'quantite': quantite,
      'qualite': qualite,
      'commentaireAgent': commentaireAgent.trim(),
      'creePar': agentMaitrise,
      'statut': 'Feuille créée',
    };

    resultatsVeille.add(resultat);

    final feuille = <String, dynamic>{
      'id': compteurReunionMatinale,
      'numero': genererNumeroReunion(maintenant),
      'date': formaterDateReunion(maintenant),
      'heureCreation': formaterHeureReunion(maintenant),
      'dateCreationIso': maintenant.toIso8601String(),
      'atelier': atelier,
      'ligne': ligne,
      'equipe': equipe,
      'agentMaitrise': agentMaitrise,
      'objectif': objectif,
      'production': production,
      'quantite': quantite,
      'qualite': qualite,
      'commentaireAgent': commentaireAgent.trim(),
      'statut': statutEnAttenteLeader,
      'envoyeeAuLeader': true,
      'vueParLeader': false,
      'dateOuvertureLeader': null,
      'dateValidation': null,
      'dateArchivage': null,
      'pointsReunion': <Map<String, dynamic>>[],
    };

    reunionsMatinales.add(feuille);
    return feuille;
  }

  static List<Map<String, dynamic>> get feuillesActives {
    return reunionsMatinales.where((feuille) {
      return feuille['statut'] != statutArchivee;
    }).toList();
  }

  static List<Map<String, dynamic>> get feuillesArchivees {
    return reunionsMatinales.where((feuille) {
      return feuille['statut'] == statutArchivee;
    }).toList();
  }

  static List<Map<String, dynamic>> get feuillesEnAttenteLeader {
    return reunionsMatinales.where((feuille) {
      return feuille['statut'] == statutEnAttenteLeader;
    }).toList();
  }

  static int get nombreFeuillesEnAttenteLeader {
    return feuillesEnAttenteLeader.length;
  }

  static Map<String, dynamic>? get derniereFeuilleActive {
    final actives = feuillesActives;

    if (actives.isEmpty) {
      return null;
    }

    return actives.last;
  }

  static Map<String, dynamic>? feuilleParId(dynamic id) {
    for (final feuille in reunionsMatinales) {
      if (feuille['id'] == id) {
        return feuille;
      }
    }

    return null;
  }

  static bool feuilleExistePour({
    required String date,
    required String atelier,
    required String ligne,
    required String equipe,
  }) {
    return reunionsMatinales.any((feuille) {
      return feuille['date'] == date &&
          feuille['atelier'] == atelier &&
          feuille['ligne'] == ligne &&
          feuille['equipe'] == equipe &&
          feuille['statut'] != statutArchivee;
    });
  }

  static void marquerFeuilleOuverteParLeader(
    Map<String, dynamic> feuille,
  ) {
    feuille['vueParLeader'] = true;
    feuille['dateOuvertureLeader'] =
        DateTime.now().toIso8601String();

    if (feuille['statut'] == statutEnAttenteLeader) {
      feuille['statut'] = statutEnCours;
    }
  }

  static void terminerFeuille(
    Map<String, dynamic> feuille,
  ) {
    feuille['statut'] = statutTerminee;
    feuille['dateValidation'] =
        DateTime.now().toIso8601String();
  }

  static void archiverFeuille(
    Map<String, dynamic> feuille,
  ) {
    feuille['statutAvantArchivage'] =
        feuille['statut'];

    feuille['statut'] = statutArchivee;

    feuille['dateArchivage'] =
        DateTime.now().toIso8601String();
  }

  static void restaurerFeuille(
    Map<String, dynamic> feuille,
  ) {
    final ancienStatut =
        (feuille['statutAvantArchivage'] ?? '').toString();

    feuille['statut'] = ancienStatut.isEmpty
        ? statutTerminee
        : ancienStatut;

    feuille['dateArchivage'] = null;
  }

  static bool supprimerFeuille(
    Map<String, dynamic> feuille,
  ) {
    final bool supprimee =
        reunionsMatinales.remove(feuille);

    final dynamic idResultat = feuille['id'];

    resultatsVeille.removeWhere(
      (resultat) => resultat['id'] == idResultat,
    );

    return supprimee;
  }
}
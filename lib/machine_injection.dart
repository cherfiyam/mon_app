class MachineInjection {
  final String code;
  final String nom;
  final double pressionMin;
  final double pressionMax;
  final List<String> points;

  const MachineInjection({
    required this.code,
    required this.nom,
    required this.pressionMin,
    required this.pressionMax,
    required this.points,
  });

  bool pressionConforme(double valeur) =>
      valeur.isFinite && valeur >= pressionMin && valeur <= pressionMax;
}

class CatalogueInjection {
  // Valeurs fictives pour la démonstration, PAS des consignes machine.
  // À remplacer par les limites approuvées pour le point de mesure précis.
  static const machines = <MachineInjection>[
    MachineInjection(
      code: 'INJ100',
      nom: 'Presse injection 100T',
      pressionMin: 0,
      pressionMax: 6,
      points: [
        'Absence de fuite hydraulique',
        'Absence de fuite pneumatique',
        'Température contrôlée',
        'Moule correctement fixé',
        'Protections de sécurité en place',
        'Refroidissement contrôlé',
        'Capteurs vérifiés',
        'Absence de bruit anormal',
      ],
    ),
    MachineInjection(
      code: 'INJ1800',
      nom: 'Presse injection 1800T',
      pressionMin: 0,
      pressionMax: 6,
      points: [
        'Absence de fuite hydraulique',
        'Absence de fuite pneumatique',
        'Température contrôlée',
        'Moule correctement fixé',
        'Protections de sécurité en place',
        'Refroidissement contrôlé',
        'Capteurs vérifiés',
        'Absence de bruit anormal',
      ],
    ),
  ];

  static const matierePoints = <String>[
    'Référence matière conforme à l’ordre de fabrication',
    'Identification et traçabilité du lot vérifiées',
    'Emballage et matière sans contamination visible',
    'Séchage réalisé selon la fiche matière approuvée',
    'Alimentation matière correctement raccordée',
    'Absence de mélange de matières non autorisé',
    'Quantité disponible suffisante pour le lancement',
  ];

  static const pannes = <String>[
    'Pression hors plage',
    'Fuite hydraulique',
    'Fuite pneumatique',
    'Température anormale',
    'Moule mal fixé',
    'Défaut de sécurité',
    'Défaut de refroidissement',
    'Capteur défaillant',
    'Défaut électrique',
    'Bruit anormal',
    'Autre panne',
  ];

  static const anomaliesMatiere = <String>[
    'Mauvaise référence matière',
    'Lot non identifié',
    'Matière contaminée',
    'Séchage non conforme',
    'Alimentation matière défaillante',
    'Mélange de matières',
    'Quantité insuffisante',
    'Autre anomalie matière',
  ];
}

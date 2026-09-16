import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app_data.dart';

class RapportExportService {
  RapportExportService._();

  static String _texte(dynamic value) => (value ?? '').toString();

  static String _horodatageFichier() {
    final now = DateTime.now();
    return '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
  }

  static Future<Directory> _dossierDocuments() async {
    return getApplicationDocumentsDirectory();
  }

  static CellValue _cellule(dynamic value) {
    if (value is int) return IntCellValue(value);
    if (value is double) return DoubleCellValue(value);
    if (value is num) return DoubleCellValue(value.toDouble());
    if (value is bool) return BoolCellValue(value);
    return TextCellValue(_texte(value));
  }

  static List<CellValue> _ligneExcel(List<dynamic> values) {
    return values.map(_cellule).toList();
  }

  static void _ajouterEntetes(Sheet feuille, List<String> entetes) {
    feuille.appendRow(_ligneExcel(entetes));
    for (var colonne = 0; colonne < entetes.length; colonne++) {
      feuille.setColumnWidth(colonne, 22);
    }
  }

  static Future<File> creerExcel() async {
    final excel = Excel.createExcel();

    final feuilleParDefaut = excel.getDefaultSheet();
    if (feuilleParDefaut != null) {
      excel.rename(feuilleParDefaut, 'Rapports');
    }

    _remplirRapports(excel['Rapports']);
    _remplirResultatsVeille(excel['Résultats veille']);
    _remplirReunions(excel['Réunions']);
    _remplirChecklists(excel['Checklists']);
    _remplirDefauts(excel['Défauts']);

    final bytes = excel.save();
    if (bytes == null) {
      throw Exception('Impossible de générer le fichier Excel.');
    }

    final dossier = await _dossierDocuments();
    final fichier = File(
      '${dossier.path}/rapport_hyoujun_${_horodatageFichier()}.xlsx',
    );

    await fichier.writeAsBytes(bytes, flush: true);
    return fichier;
  }

  static void _remplirRapports(Sheet feuille) {
    _ajouterEntetes(feuille, [
      'N°',
      'Date',
      'Heure',
      'Leader',
      'Zone',
      'Équipe',
      'Objectif',
      'Production',
      'Quantité',
      'Qualité (%)',
      'Défauts ouverts',
      'Commentaire Agent de maîtrise',
      'Commentaire Leader',
      'Document',
    ]);

    for (var index = 0; index < AppData.managerReports.length; index++) {
      final rapport = AppData.managerReports[index];
      feuille.appendRow(_ligneExcel([
        index + 1,
        rapport['date'],
        rapport['heure'],
        rapport['leader'],
        rapport['zone'],
        rapport['shift'],
        rapport['objectif'],
        rapport['production'],
        rapport['quantite'],
        rapport['qualite'],
        rapport['nombreDefautsOuverts'],
        rapport['commentaireAgent'],
        rapport['commentaireLeader'],
        rapport['document'],
      ]));
    }
  }

  static void _remplirResultatsVeille(Sheet feuille) {
    _ajouterEntetes(feuille, [
      'N°',
      'Date',
      'Heure',
      'Atelier',
      'Ligne',
      'Équipe',
      'Objectif',
      'Production',
      'Quantité',
      'Qualité (%)',
      'Commentaire Agent de maîtrise',
    ]);

    for (final resultat in AppData.resultatsVeille) {
      feuille.appendRow(_ligneExcel([
        resultat['id'],
        resultat['date'],
        resultat['heure'],
        resultat['atelier'],
        resultat['ligne'],
        resultat['equipe'],
        resultat['objectif'],
        resultat['production'],
        resultat['quantite'],
        resultat['qualite'],
        resultat['commentaireAgent'],
      ]));
    }
  }

  static void _remplirReunions(Sheet feuille) {
    _ajouterEntetes(feuille, [
      'N°',
      'Date',
      'Heure',
      'Leader',
      'Atelier',
      'Ligne',
      'Équipe',
      'Objectif',
      'Production',
      'Quantité',
      'Qualité (%)',
      'Défauts ouverts',
      'Nombre de checklists',
      'Commentaire Agent de maîtrise',
      'Commentaire Leader',
      'Document',
      'Statut',
    ]);

    for (final reunion in AppData.reunionsMatinales) {
      feuille.appendRow(_ligneExcel([
        reunion['id'],
        reunion['date'],
        reunion['heure'],
        reunion['leader'],
        reunion['atelier'],
        reunion['ligne'],
        reunion['equipe'],
        reunion['objectif'],
        reunion['production'],
        reunion['quantite'],
        reunion['qualite'],
        reunion['nombreDefautsOuverts'],
        reunion['nombreChecklists'],
        reunion['commentaireAgent'],
        reunion['commentaireLeader'],
        reunion['document'],
        reunion['statut'],
      ]));
    }
  }

  static void _remplirChecklists(Sheet feuille) {
    _ajouterEntetes(feuille, [
      'N°',
      'Date',
      'Heure',
      'Opérateur',
      'Atelier',
      'Ligne',
      'Poste',
      'Checklist',
      'Nombre d’anomalies',
      'Statut',
      'Couleur',
    ]);

    for (final checklist in AppData.historiqueChecklists) {
      feuille.appendRow(_ligneExcel([
        checklist['id'],
        checklist['date'],
        checklist['heure'],
        checklist['operateur'],
        checklist['atelier'],
        checklist['ligne'],
        checklist['poste'],
        checklist['checklist'],
        checklist['nombreAnomalies'],
        checklist['statut'],
        checklist['couleur'],
      ]));
    }
  }

  static void _remplirDefauts(Sheet feuille) {
    _ajouterEntetes(feuille, [
      'N°',
      'Date',
      'Heure',
      'Opérateur',
      'Atelier',
      'Ligne',
      'Poste',
      'Contrôle',
      'Description',
      'Priorité',
      'Statut',
      'Responsable',
      'Décision',
      'Action corrective',
      'Corrigé par',
    ]);

    for (final defaut in AppData.defauts) {
      feuille.appendRow(_ligneExcel([
        defaut['id'],
        defaut['date'],
        defaut['heure'],
        defaut['operateur'],
        defaut['atelier'],
        defaut['ligne'],
        defaut['poste'],
        defaut['controle'],
        defaut['description'],
        defaut['priorite'],
        defaut['statut'],
        defaut['responsable'],
        defaut['decision'],
        defaut['actionCorrective'],
        defaut['corrigePar'],
      ]));
    }
  }

  static String _celluleCsv(dynamic value) {
    final texte = _texte(value).replaceAll('"', '""');
    return '"$texte"';
  }

  static Future<File> creerCsv() async {
    final contenu = StringBuffer();

    final entetes = [
      'N°',
      'Date',
      'Heure',
      'Leader',
      'Zone',
      'Équipe',
      'Objectif',
      'Production',
      'Quantité',
      'Qualité',
      'Défauts ouverts',
      'Commentaire Agent de maîtrise',
      'Commentaire Leader',
      'Document',
    ];

    contenu.writeln(entetes.map(_celluleCsv).join(';'));

    for (var index = 0; index < AppData.managerReports.length; index++) {
      final rapport = AppData.managerReports[index];
      contenu.writeln([
        index + 1,
        rapport['date'],
        rapport['heure'],
        rapport['leader'],
        rapport['zone'],
        rapport['shift'],
        rapport['objectif'],
        rapport['production'],
        rapport['quantite'],
        rapport['qualite'],
        rapport['nombreDefautsOuverts'],
        rapport['commentaireAgent'],
        rapport['commentaireLeader'],
        rapport['document'],
      ].map(_celluleCsv).join(';'));
    }

    final dossier = await _dossierDocuments();
    final fichier = File(
      '${dossier.path}/rapport_hyoujun_${_horodatageFichier()}.csv',
    );

    await fichier.writeAsBytes(
      [0xEF, 0xBB, 0xBF, ...utf8.encode(contenu.toString())],
      flush: true,
    );

    return fichier;
  }

  static Future<void> partager(File fichier) async {
    if (!await fichier.exists()) {
      throw Exception('Le fichier à partager est introuvable.');
    }

    await Share.shareXFiles(
      [XFile(fichier.path)],
      subject: 'Rapport Hyoujun Subi',
      text: 'Rapport de production Hyoujun Subi',
    );
  }
}

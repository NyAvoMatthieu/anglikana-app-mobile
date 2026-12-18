import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

/// Résultat d'un appel à [ImportDonneesService.importerSiNecessaire].
class ImportResultat {
  /// Vrai si le fichier de données réelles existe et est valide.
  final bool donneesReelles;

  /// Vrai si l'import a eu lieu pendant cet appel (nouvelle version).
  final bool importe;

  /// Version (empreinte du script SQL) des données présentes en base.
  final String? version;

  /// Nombre de lignes par table après import.
  final Map<String, int> lignes;

  const ImportResultat({
    required this.donneesReelles,
    this.importe = false,
    this.version,
    this.lignes = const {},
  });

  const ImportResultat.aucuneDonnee() : this(donneesReelles: false);

  String resume() {
    if (!donneesReelles) return 'Aucune donnée PostgreSQL embarquée.';
    final detail = lignes.entries.map((e) => '${e.key}=${e.value}').join(', ');
    return '${importe ? 'Import effectué' : 'Données déjà à jour'} '
        '(version $version) : $detail';
  }
}

/// Importe dans SQLite les données exportées du back-office (PostgreSQL).
///
/// Le fichier `assets/data/aca_data.json` est produit par
/// `dart tool/postgres_vers_sqlite.dart data.sql`. Il n'est pas versionné
/// (données confidentielles) : s'il est absent, l'application démarre sans
/// données réelles.
///
/// L'import remplace les tables métier (hiérarchie, églises, clergé, horaires,
/// ressources, photos) en une seule transaction, et seulement quand la version
/// du fichier change. Les tables `utilisateur` et `contribution` ne sont
/// jamais touchées.
class ImportDonneesService {
  ImportDonneesService._();

  static const String cheminAsset = 'assets/data/aca_data.json';
  static const String _cleVersion = 'donnees_version';

  /// Tables importées, parents d'abord.
  static const List<String> tablesOrdre = [
    'role',
    'clerge',
    'type_ressource',
    'diocese',
    'region',
    'district',
    'paroisse',
    'eglise',
    'horaire_culte',
    'ressource',
    'photo',
  ];

  static Future<ImportResultat> importerSiNecessaire({
    AssetBundle? bundle,
    Database? base,
  }) async {
    final donnees = await _lireAsset(bundle ?? rootBundle);
    if (donnees == null) return const ImportResultat.aucuneDonnee();

    final db = base ?? await DatabaseHelper.instance.database;
    final version = donnees['version'] as String;

    final actuelle = await _versionEnBase(db);
    if (actuelle == version) {
      return ImportResultat(
        donneesReelles: true,
        version: version,
        lignes: await _compter(db),
      );
    }

    await _remplacer(db, donnees['tables'] as Map<String, dynamic>, version);
    return ImportResultat(
      donneesReelles: true,
      importe: true,
      version: version,
      lignes: await _compter(db),
    );
  }

  /// Lit et valide le JSON ; `null` si absent ou inutilisable.
  static Future<Map<String, dynamic>?> _lireAsset(AssetBundle bundle) async {
    final String texte;
    try {
      texte = await bundle.loadString(cheminAsset);
    } catch (_) {
      return null; // asset non fourni
    }
    try {
      final json = jsonDecode(texte);
      if (json is! Map<String, dynamic>) return null;
      if (json['format'] != 1) return null;
      final version = json['version'];
      final tables = json['tables'];
      if (version is! String || version.isEmpty || tables is! Map) return null;
      final aDesLignes = tables.values.any((t) => t is List && t.isNotEmpty);
      return aDesLignes ? json : null;
    } catch (e) {
      debugPrint('aca_data.json illisible : $e');
      return null;
    }
  }

  static Future<String?> _versionEnBase(Database db) async {
    final lignes = await db.query(
      'meta',
      columns: ['valeur'],
      where: 'cle = ?',
      whereArgs: [_cleVersion],
    );
    return lignes.isEmpty ? null : lignes.first['valeur'] as String?;
  }

  static Future<Map<String, int>> _compter(Database db) async {
    final resultat = <String, int>{};
    for (final table in tablesOrdre) {
      resultat[table] = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM $table'),
          ) ??
          0;
    }
    return resultat;
  }

  static Future<void> _remplacer(
    Database db,
    Map<String, dynamic> tables,
    String version,
  ) async {
    // Les clés étrangères sont suspendues le temps du remplacement (elles
    // ne peuvent pas être changées à l'intérieur d'une transaction), puis
    // revérifiées avant validation.
    await db.execute('PRAGMA foreign_keys = OFF');
    try {
      await db.transaction((txn) async {
        // Un compte local ne doit pas pointer vers un clergé supprimé.
        await txn.update('utilisateur', {'clerge_id': null});
        for (final table in tablesOrdre.reversed) {
          await txn.delete(table);
        }

        for (final table in tablesOrdre) {
          final lignes = tables[table];
          if (lignes is! List || lignes.isEmpty) continue;
          final colonnesBase = (await txn.rawQuery('PRAGMA table_info($table)'))
              .map((c) => c['name'] as String)
              .toSet();
          final batch = txn.batch();
          for (final ligne in lignes) {
            final valeurs = <String, Object?>{
              for (final e in (ligne as Map<String, dynamic>).entries)
                if (colonnesBase.contains(e.key)) e.key: e.value,
            };
            batch.insert(table, valeurs);
          }
          await batch.commit(noResult: true);
        }

        final violations = await txn.rawQuery('PRAGMA foreign_key_check');
        if (violations.isNotEmpty) {
          throw StateError(
            'Import annulé : ${violations.length} clé(s) étrangère(s) '
            'invalide(s), première : ${violations.first}',
          );
        }

        await txn.insert('meta', {
          'cle': _cleVersion,
          'valeur': version,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
    } finally {
      await db.execute('PRAGMA foreign_keys = ON');
    }
  }
}

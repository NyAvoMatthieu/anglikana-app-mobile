// Convertit un export SQL PostgreSQL du back-office (INSERT ... VALUES) en
// fichier JSON importable par l'application mobile dans SQLite.
//
// Usage (depuis la racine du projet Flutter) :
//   dart tool/postgres_vers_sqlite.dart data.sql
//   dart tool/postgres_vers_sqlite.dart data.sql assets/data/aca_data.json
//
// Ce que fait l'outil :
//  * lit uniquement les INSERT (le schéma est celui de DatabaseHelper) ;
//  * attribue les id implicites (SERIAL) dans l'ordre d'insertion, comme
//    PostgreSQL ; si l'export contient la colonne id, il est conservé ;
//  * ignore les lignes supprimées logiquement (etat = -1) et celles qui en
//    dépendent ;
//  * ne copie JAMAIS utilisateur, contribution ni import_* (mots de passe,
//    historique technique) ;
//  * convertit les géométries PostGIS (EWKB hexadécimal) en WKT ;
//  * affiche un rapport de contrôle (sans données personnelles).

import 'dart:convert';
import 'dart:io';

import '../lib/utils/ewkb.dart';

/// Tables exportées vers le mobile, dans l'ordre d'insertion (parents
/// d'abord) et avec les seules colonnes qui existent dans SQLite.
const Map<String, List<String>> colonnesMobile = {
  'role': ['id', 'nom', 'niveau', 'description'],
  'clerge': [
    'id',
    'nom',
    'prenom',
    'date_naissance',
    'hierarchie',
    'telephone',
    'email',
    'role_id',
  ],
  'type_ressource': ['id', 'nom'],
  'diocese': [
    'id',
    'nom',
    'carte_qgis',
    'presentation',
    'coordonnees',
    'responsable_id',
  ],
  'region': ['id', 'nom', 'carte_qgis', 'diocese_id', 'responsable_id'],
  'district': ['id', 'nom', 'carte_qgis', 'region_id', 'responsable_id'],
  'paroisse': ['id', 'nom', 'carte_qgis', 'district_id', 'responsable_id'],
  'eglise': [
    'id',
    'nom',
    'adresse',
    'localisation',
    'historique',
    'lien_facebook',
    'paroisse_id',
    'responsable_id',
  ],
  'horaire_culte': ['id', 'jour', 'libelle', 'debut', 'fin', 'eglise_id'],
  'ressource': [
    'id',
    'nom',
    'adresse',
    'localisation',
    'type_id',
    'eglise_id',
    'responsable_id',
  ],
  'photo': [
    'id',
    'url',
    'description',
    'date_ajout',
    'type_entite',
    'entite_id',
  ],
};

/// Comportement d'une clé étrangère :
///  * [requis]     : colonne NOT NULL ; ligne écartée si vide ou si le parent
///                   n'est pas conservé ;
///  * [cascade]    : colonne facultative ; une valeur vide est conservée, mais
///                   la ligne est écartée si son parent n'est pas conservé
///                   (ON DELETE CASCADE) ;
///  * [mettreNull] : colonne facultative ; remise à vide si le parent est
///                   absent (ON DELETE SET NULL).
enum _Si { requis, cascade, mettreNull }

class _Fk {
  final String colonne;
  final String parent;
  final _Si si;
  const _Fk(this.colonne, this.parent, this.si);
}

const Map<String, List<_Fk>> _cles = {
  'clerge': [_Fk('role_id', 'role', _Si.mettreNull)],
  'diocese': [_Fk('responsable_id', 'clerge', _Si.mettreNull)],
  'region': [
    _Fk('diocese_id', 'diocese', _Si.requis),
    _Fk('responsable_id', 'clerge', _Si.mettreNull),
  ],
  'district': [
    _Fk('region_id', 'region', _Si.requis),
    _Fk('responsable_id', 'clerge', _Si.mettreNull),
  ],
  'paroisse': [
    _Fk('district_id', 'district', _Si.requis),
    _Fk('responsable_id', 'clerge', _Si.mettreNull),
  ],
  'eglise': [
    _Fk('paroisse_id', 'paroisse', _Si.requis),
    _Fk('responsable_id', 'clerge', _Si.mettreNull),
  ],
  'horaire_culte': [_Fk('eglise_id', 'eglise', _Si.requis)],
  'ressource': [
    _Fk('type_id', 'type_ressource', _Si.mettreNull),
    // ON DELETE CASCADE côté PostgreSQL : une ressource d'une église
    // supprimée disparaît aussi.
    _Fk('eglise_id', 'eglise', _Si.cascade),
    _Fk('responsable_id', 'clerge', _Si.mettreNull),
  ],
};

/// Comptes techniques du back-office (import automatique...) : le clergé qui
/// leur est rattaché n'est pas une vraie personne et n'a rien à faire dans
/// l'application.
const Set<String> comptesTechniques = {'admin.import'};

/// Rectangle englobant Madagascar (large) pour repérer longitude/latitude
/// inversées ou coordonnées aberrantes.
const double _lonMin = 42, _lonMax = 51, _latMin = -26, _latMax = -11;

// ---------------------------------------------------------------------------
// 1. Lecture du SQL
// ---------------------------------------------------------------------------

/// Un `INSERT INTO table (colonnes) VALUES (...),(...)`.
class InsertSql {
  final String table;
  final List<String> colonnes;
  final List<List<Object?>> lignes;

  const InsertSql(this.table, this.colonnes, this.lignes);
}

/// Découpe le script en instructions (sur les `;` hors chaînes et hors
/// commentaires `--` / `/* */`).
List<String> decouperInstructions(String sql) {
  final instructions = <String>[];
  final tampon = StringBuffer();
  final n = sql.length;
  var i = 0;
  while (i < n) {
    final c = sql[i];
    if (c == "'") {
      tampon.write(c);
      i++;
      while (i < n) {
        final d = sql[i];
        tampon.write(d);
        i++;
        if (d == "'") {
          if (i < n && sql[i] == "'") {
            tampon.write("'");
            i++;
            continue;
          }
          break;
        }
      }
      continue;
    }
    if (c == '-' && i + 1 < n && sql[i + 1] == '-') {
      while (i < n && sql[i] != '\n') {
        i++;
      }
      continue;
    }
    if (c == '/' && i + 1 < n && sql[i + 1] == '*') {
      final fin = sql.indexOf('*/', i + 2);
      i = fin < 0 ? n : fin + 2;
      continue;
    }
    if (c == ';') {
      final instruction = tampon.toString().trim();
      if (instruction.isNotEmpty) instructions.add(instruction);
      tampon.clear();
      i++;
      continue;
    }
    tampon.write(c);
    i++;
  }
  final reste = tampon.toString().trim();
  if (reste.isNotEmpty) instructions.add(reste);
  return instructions;
}

final RegExp _enteteInsert = RegExp(
  r'^INSERT\s+INTO\s+(?:"?public"?\s*\.\s*)?"?(\w+)"?\s*\(([^)]*)\)\s*VALUES\s*',
  caseSensitive: false,
  dotAll: true,
);

/// Extrait tous les INSERT d'un script SQL.
List<InsertSql> extraireInserts(String sql) {
  final resultat = <InsertSql>[];
  for (final instruction in decouperInstructions(sql)) {
    final entete = _enteteInsert.firstMatch(instruction);
    if (entete == null) continue;
    final table = entete.group(1)!.toLowerCase();
    final colonnes = entete
        .group(2)!
        .split(',')
        .map((c) => c.trim().replaceAll('"', '').toLowerCase())
        .toList();
    final lignes = _lireLignes(instruction, entete.end);
    for (final ligne in lignes) {
      if (ligne.length != colonnes.length) {
        throw FormatException(
          'INSERT ${table}: ${ligne.length} valeurs pour '
          '${colonnes.length} colonnes.',
        );
      }
    }
    resultat.add(InsertSql(table, colonnes, lignes));
  }
  return resultat;
}

List<List<Object?>> _lireLignes(String s, int debut) {
  final lignes = <List<Object?>>[];
  final n = s.length;
  var i = debut;

  void espaces() {
    while (i < n && ' \t\r\n'.contains(s[i])) {
      i++;
    }
  }

  while (true) {
    espaces();
    while (i < n && s[i] == ',') {
      i++;
      espaces();
    }
    if (i >= n) break;
    if (s[i] != '(') {
      // ex. « ON CONFLICT ... » : tout ce qui suit les lignes est ignoré.
      break;
    }
    i++;
    final ligne = <Object?>[];
    while (true) {
      espaces();
      if (i >= n) throw const FormatException('Ligne VALUES non terminée.');
      if (s[i] == "'") {
        i++;
        final texte = StringBuffer();
        while (true) {
          if (i >= n) throw const FormatException('Chaîne non terminée.');
          if (s[i] == "'") {
            if (i + 1 < n && s[i + 1] == "'") {
              texte.write("'");
              i += 2;
              continue;
            }
            i++;
            break;
          }
          texte.write(s[i]);
          i++;
        }
        ligne.add(texte.toString());
      } else {
        final debutJeton = i;
        while (i < n && s[i] != ',' && s[i] != ')') {
          i++;
        }
        ligne.add(_jeton(s.substring(debutJeton, i).trim()));
      }
      espaces();
      if (i < n && s[i] == ',') {
        i++;
        continue;
      }
      if (i < n && s[i] == ')') {
        i++;
        break;
      }
      throw const FormatException('Syntaxe VALUES inattendue.');
    }
    lignes.add(ligne);
  }
  return lignes;
}

Object? _jeton(String t) {
  final bas = t.toLowerCase();
  if (bas == 'null') return null;
  if (bas == 'true') return true;
  if (bas == 'false') return false;
  final entier = int.tryParse(t);
  if (entier != null) return entier;
  final reel = double.tryParse(t);
  if (reel != null) return reel;
  throw FormatException('Valeur SQL non gérée : « $t » (fonction, cast...).');
}

// ---------------------------------------------------------------------------
// 2. Conversion
// ---------------------------------------------------------------------------

class ResultatConversion {
  /// Lignes prêtes pour SQLite, par table.
  final Map<String, List<Map<String, Object?>>> tables;

  /// Compteurs « raison -> nombre » (lignes écartées, valeurs corrigées...).
  final Map<String, int> ecartees;

  /// Avertissements lisibles (jamais de donnée personnelle).
  final List<String> avertissements;

  /// Lignes lues par table (avant filtrage).
  final Map<String, int> lues;

  const ResultatConversion(
    this.tables,
    this.ecartees,
    this.avertissements,
    this.lues,
  );
}

ResultatConversion convertirSql(String sql) {
  final inserts = extraireInserts(sql);

  // 2.1 Lignes brutes avec id attribués comme le ferait SERIAL.
  final brutes = <String, List<Map<String, Object?>>>{};
  final compteurs = <String, int>{};
  final lues = <String, int>{};
  for (final insert in inserts) {
    final lignes = brutes.putIfAbsent(insert.table, () => []);
    lues[insert.table] = (lues[insert.table] ?? 0) + insert.lignes.length;
    for (final valeurs in insert.lignes) {
      final ligne = <String, Object?>{
        for (var k = 0; k < insert.colonnes.length; k++)
          insert.colonnes[k]: valeurs[k],
      };
      final idExplicite = ligne['id'];
      if (idExplicite is int) {
        if (idExplicite > (compteurs[insert.table] ?? 0)) {
          compteurs[insert.table] = idExplicite;
        }
      } else {
        compteurs[insert.table] = (compteurs[insert.table] ?? 0) + 1;
        ligne['id'] = compteurs[insert.table];
      }
      lignes.add(ligne);
    }
  }

  final ecartees = <String, int>{};
  final avertissements = <String>[];
  void compter(String raison) => ecartees[raison] = (ecartees[raison] ?? 0) + 1;

  // 2.2 Comptes techniques -> clergé à exclure.
  final clergeTechnique = <int>{};
  for (final u in brutes['utilisateur'] ?? const <Map<String, Object?>>[]) {
    final nom = u['nom_utilisateur'];
    final clergeId = u['clerge_id'];
    if (nom is String && comptesTechniques.contains(nom) && clergeId is int) {
      clergeTechnique.add(clergeId);
    }
  }

  // 2.3 Filtrage + nettoyage table par table.
  final tables = <String, List<Map<String, Object?>>>{};
  final conserves = <String, Set<int>>{};

  for (final entree in colonnesMobile.entries) {
    final table = entree.key;
    final colonnes = entree.value;
    final sortie = <Map<String, Object?>>[];
    final ids = <int>{};

    for (final ligne in brutes[table] ?? const <Map<String, Object?>>[]) {
      final id = ligne['id'] as int;

      // Suppression logique.
      if (ligne['etat'] == -1) {
        compter('$table : supprimé logiquement (etat = -1)');
        continue;
      }
      if (table == 'clerge' && clergeTechnique.contains(id)) {
        compter('clerge : compte technique du back-office');
        continue;
      }

      // Clés étrangères.
      var garder = true;
      for (final fk in _cles[table] ?? const <_Fk>[]) {
        final valeur = ligne[fk.colonne];
        if (valeur == null) {
          if (fk.si == _Si.requis) {
            compter('$table : ${fk.colonne} vide');
            garder = false;
            break;
          }
          continue;
        }
        if (!(conserves[fk.parent]?.contains(valeur) ?? false)) {
          if (fk.si != _Si.mettreNull) {
            compter('$table : ${fk.parent} parent absent');
            garder = false;
            break;
          }
          ligne[fk.colonne] = null;
          compter('$table : ${fk.colonne} remis à vide (${fk.parent} absent)');
        }
      }
      if (!garder) continue;

      // Photos : entité parente selon type_entite.
      if (table == 'photo') {
        final type = ligne['type_entite'];
        final cible = ligne['entite_id'];
        const parents = {
          'eglise': 'eglise',
          'ressource': 'ressource',
          'clerge': 'clerge',
        };
        final parent = parents[type];
        if (parent == null || !(conserves[parent]?.contains(cible) ?? false)) {
          compter('photo : entité "$type" absente');
          continue;
        }
      }

      if (table == 'photo') {
        final url = (ligne['url'] as String?) ?? '';
        if (RegExp(
          r'^https?://(www\.)?example\.(com|org|net)/',
        ).hasMatch(url)) {
          avertissements.add(
            'photo #$id : URL d\'exemple (example.com) — image introuvable '
            'sur mobile.',
          );
        }
      }

      final nettoyee = _nettoyer(
        table,
        ligne,
        colonnes,
        avertissements,
        compter,
      );
      if (nettoyee == null) continue;
      sortie.add(nettoyee);
      ids.add(id);
    }
    tables[table] = sortie;
    conserves[table] = ids;
  }

  return ResultatConversion(tables, ecartees, avertissements, lues);
}

Map<String, Object?>? _nettoyer(
  String table,
  Map<String, Object?> ligne,
  List<String> colonnes,
  List<String> avertissements,
  void Function(String) compter,
) {
  final sortie = <String, Object?>{};
  for (final colonne in colonnes) {
    var valeur = ligne[colonne];
    if (valeur is String) {
      valeur = valeur.trim();
      if (valeur == '') valeur = null;
    }
    sortie[colonne] = valeur;
  }
  final id = ligne['id'];

  // SQLite : clerge.prenom NOT NULL.
  if (table == 'clerge' && sortie['prenom'] == null) {
    sortie['prenom'] = '';
    compter('clerge : prénom vide remplacé par ""');
  }

  // Horaires : SQLite exige jour, debut, fin ; on enlève les secondes.
  if (table == 'horaire_culte') {
    for (final c in ['debut', 'fin']) {
      final v = sortie[c];
      if (v is String) {
        final m = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?').firstMatch(v);
        if (m != null) {
          sortie[c] = '${m.group(1)!.padLeft(2, '0')}:${m.group(2)}';
        }
      }
    }
    if (sortie['jour'] == null ||
        sortie['debut'] == null ||
        sortie['fin'] == null) {
      compter('horaire_culte : jour/début/fin manquant');
      return null;
    }
  }

  // Géométries : EWKB hexadécimal -> WKT.
  for (final colonne in ['carte_qgis', 'localisation']) {
    if (!sortie.containsKey(colonne)) continue;
    final brut = sortie[colonne];
    if (brut is! String) continue;
    if (Ewkb.estHex(brut)) {
      final wkt = Ewkb.versWkt(brut);
      if (wkt == null) {
        avertissements.add('$table #$id : $colonne illisible (ignorée).');
        compter('$table : $colonne illisible');
        sortie[colonne] = null;
        continue;
      }
      sortie[colonne] = wkt;
    }
    final point = _premierPoint(sortie[colonne] as String);
    if (point != null &&
        (point.$1 < _lonMin ||
            point.$1 > _lonMax ||
            point.$2 < _latMin ||
            point.$2 > _latMax)) {
      avertissements.add(
        '$table #$id : $colonne hors de Madagascar '
        '(lon ${point.$1}, lat ${point.$2}) — longitude/latitude inversées ?',
      );
    }
  }
  return sortie;
}

/// Premier couple (lon, lat) d'un WKT, pour le contrôle de plausibilité.
(double, double)? _premierPoint(String wkt) {
  final m = RegExp(r'(-?\d+(?:\.\d+)?)\s+(-?\d+(?:\.\d+)?)').firstMatch(wkt);
  if (m == null) return null;
  return (double.parse(m.group(1)!), double.parse(m.group(2)!));
}

/// Empreinte FNV-1a 32 bits du script : sert de numéro de version des
/// données (l'application ne réimporte que si elle change).
String empreinte(String texte) {
  var h = 0x811C9DC5;
  for (final c in texte.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h.toRadixString(16).padLeft(8, '0');
}

Map<String, Object?> versJson(
  ResultatConversion r,
  String sql,
  String source,
) => {
  'format': 1,
  'version': empreinte(sql),
  'source': source,
  'genere_le': DateTime.now().toUtc().toIso8601String(),
  'tables': r.tables,
};

// ---------------------------------------------------------------------------
// 3. Programme
// ---------------------------------------------------------------------------

String _lireTexte(File fichier) {
  final octets = fichier.readAsBytesSync();
  // PowerShell (« > data.sql ») produit parfois de l'UTF-16 LE avec BOM.
  if (octets.length >= 2 && octets[0] == 0xFF && octets[1] == 0xFE) {
    final unites = <int>[];
    for (var i = 2; i + 1 < octets.length; i += 2) {
      unites.add(octets[i] | (octets[i + 1] << 8));
    }
    return String.fromCharCodes(unites);
  }
  final debut =
      (octets.length >= 3 &&
          octets[0] == 0xEF &&
          octets[1] == 0xBB &&
          octets[2] == 0xBF)
      ? 3
      : 0;
  return utf8.decode(octets.sublist(debut), allowMalformed: true);
}

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln(
      'Usage : dart tool/postgres_vers_sqlite.dart <export.sql> [sortie.json]',
    );
    exit(64);
  }
  final entree = File(args[0]);
  if (!entree.existsSync()) {
    stderr.writeln('Fichier introuvable : ${args[0]}');
    exit(66);
  }
  final sortie = File(args.length > 1 ? args[1] : 'assets/data/aca_data.json');

  final sql = _lireTexte(entree);
  final ResultatConversion resultat;
  try {
    resultat = convertirSql(sql);
  } on FormatException catch (e) {
    stderr.writeln('Erreur de lecture du SQL : ${e.message}');
    exit(65);
  }

  if (resultat.tables.values.every((lignes) => lignes.isEmpty)) {
    stderr.writeln(
      'Aucune donnée trouvée : le fichier ne contient pas d\'INSERT '
      'reconnus (export en COPY ? utilisez pg_dump --column-inserts).',
    );
    exit(65);
  }

  sortie.parent.createSync(recursive: true);
  sortie.writeAsStringSync(
    jsonEncode(versJson(resultat, sql, entree.uri.pathSegments.last)),
  );

  stdout.writeln('Fichier écrit : ${sortie.path}');
  stdout.writeln('Version des données : ${empreinte(sql)}');
  stdout.writeln('');
  stdout.writeln('Table              lues  exportées');
  for (final table in colonnesMobile.keys) {
    stdout.writeln(
      '${table.padRight(16)} ${'${resultat.lues[table] ?? 0}'.padLeft(6)}'
      ' ${'${resultat.tables[table]!.length}'.padLeft(10)}',
    );
  }
  final eglises = resultat.tables['eglise']!;
  final sansLoc = eglises.where((e) => e['localisation'] == null).length;
  stdout.writeln('');
  stdout.writeln('Contrôles :');
  stdout.writeln('  églises sans localisation (pas de marqueur) : $sansLoc');
  for (final niveau in ['diocese', 'region', 'district', 'paroisse']) {
    final lignes = resultat.tables[niveau]!;
    final avec = lignes.where((l) => l['carte_qgis'] != null).length;
    stdout.writeln('  $niveau avec polygone : $avec / ${lignes.length}');
  }
  if (resultat.ecartees.isNotEmpty) {
    stdout.writeln('');
    stdout.writeln('Écarts / corrections :');
    resultat.ecartees.forEach((raison, n) => stdout.writeln('  $n × $raison'));
  }
  if (resultat.avertissements.isNotEmpty) {
    stdout.writeln('');
    stdout.writeln('Avertissements :');
    for (final a in resultat.avertissements) {
      stdout.writeln('  $a');
    }
  }
  stdout.writeln('');
  stdout.writeln(
    'Rappel : utilisateur, contribution et import_* ne sont pas exportés.',
  );
}

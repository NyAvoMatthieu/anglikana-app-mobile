import 'dart:typed_data';

/// Décodeur EWKB / WKB hexadécimal -> WKT, en Dart pur (aucune dépendance).
///
/// PostGIS renvoie (et exporte dans les scripts SQL) les colonnes
/// `GEOMETRY(Point|Polygon, 4326)` sous forme de chaîne hexadécimale, par
/// exemple `0101000020E6100000...` : octet d'ordre, type + drapeau SRID,
/// SRID (4326 = E6100000), puis les coordonnées (longitude, latitude).
///
/// Types gérés : Point, Polygon, MultiPolygon, avec ou sans Z/M (les valeurs
/// Z et M sont ignorées), en EWKB (PostGIS) comme en WKB ISO.
class Ewkb {
  Ewkb._();

  static final RegExp _hex = RegExp(r'^(?:[0-9A-Fa-f]{2})+$');

  /// Vrai si [valeur] ressemble à une géométrie WKB hexadécimale.
  static bool estHex(String? valeur) {
    final v = valeur?.trim() ?? '';
    // Le plus petit WKB (un point) fait 21 octets = 42 caractères hex.
    return v.length >= 42 && _hex.hasMatch(v);
  }

  /// Convertit une géométrie WKB hexadécimale en WKT (`POINT(lon lat)`,
  /// `POLYGON((...))`, `MULTIPOLYGON(((...)))`), ou `null` si elle est
  /// invalide, vide ou d'un type non géré.
  static String? versWkt(String? hex) {
    if (!estHex(hex)) return null;
    try {
      final lecteur = _Lecteur(_versOctets(hex!.trim()));
      final wkt = lecteur.geometrie();
      // Des octets en trop = donnée corrompue.
      return lecteur.termine ? wkt : null;
    } catch (_) {
      return null;
    }
  }

  static Uint8List _versOctets(String hex) {
    final octets = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < octets.length; i++) {
      octets[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return octets;
  }
}

class _Lecteur {
  final ByteData _donnees;
  int _position = 0;

  _Lecteur(Uint8List octets) : _donnees = ByteData.sublistView(octets);

  bool get termine => _position == _donnees.lengthInBytes;

  int _octet() => _donnees.getUint8(_position++);

  int _entier(Endian ordre) {
    final v = _donnees.getUint32(_position, ordre);
    _position += 4;
    return v;
  }

  double _reel(Endian ordre) {
    final v = _donnees.getFloat64(_position, ordre);
    _position += 8;
    return v;
  }

  /// Lit une géométrie complète et la renvoie en WKT ; `null` = vide/non géré.
  String? geometrie() {
    final ordre = _octet() == 1 ? Endian.little : Endian.big;
    final brut = _entier(ordre);

    var aZ = (brut & 0x80000000) != 0;
    var aM = (brut & 0x40000000) != 0;
    final aSrid = (brut & 0x20000000) != 0;
    var type = brut & 0x0FFFFFFF;
    // WKB ISO : 1001 = Point Z, 2001 = Point M, 3001 = Point ZM...
    if (type >= 3000) {
      aZ = aM = true;
      type -= 3000;
    } else if (type >= 2000) {
      aM = true;
      type -= 2000;
    } else if (type >= 1000) {
      aZ = true;
      type -= 1000;
    }
    if (aSrid) _entier(ordre);

    switch (type) {
      case 1:
        final p = _coordonnee(ordre, aZ, aM);
        return p == null ? null : 'POINT($p)';
      case 3:
        final anneaux = _anneaux(ordre, aZ, aM);
        return anneaux == null ? null : 'POLYGON($anneaux)';
      case 6:
        final n = _entier(ordre);
        final polygones = <String>[];
        for (var i = 0; i < n; i++) {
          final sous = geometrie();
          if (sous == null || !sous.startsWith('POLYGON')) return null;
          polygones.add(sous.substring('POLYGON'.length));
        }
        return polygones.isEmpty
            ? null
            : 'MULTIPOLYGON(${polygones.join(',')})';
      default:
        return null;
    }
  }

  /// `(x y, x y, ...),(trou...)` : les anneaux sans parenthèse englobante
  /// (l'appelant ajoute `POLYGON(` ... `)`) ; `null` si le polygone est vide.
  String? _anneaux(Endian ordre, bool aZ, bool aM) {
    final nbAnneaux = _entier(ordre);
    if (nbAnneaux == 0) return null;
    final anneaux = <String>[];
    for (var a = 0; a < nbAnneaux; a++) {
      final nbPoints = _entier(ordre);
      final points = <String>[];
      for (var i = 0; i < nbPoints; i++) {
        final p = _coordonnee(ordre, aZ, aM);
        if (p == null) return null;
        points.add(p);
      }
      anneaux.add('(${points.join(', ')})');
    }
    return anneaux.join(',');
  }

  /// `x y` (Z et M lus puis ignorés) ; `null` si NaN (point vide).
  String? _coordonnee(Endian ordre, bool aZ, bool aM) {
    final x = _reel(ordre);
    final y = _reel(ordre);
    if (aZ) _reel(ordre);
    if (aM) _reel(ordre);
    if (x.isNaN || y.isNaN) return null;
    return '${_nombre(x)} ${_nombre(y)}';
  }

  /// Évite la notation « 1.0e-7 » : plus lisible et toujours parsable.
  static String _nombre(double v) {
    final s = v.toString();
    return s.contains('e') || s.contains('E') ? v.toStringAsFixed(12) : s;
  }
}

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'package:anglikana_app_mobile/utils/ewkb.dart';
import 'package:anglikana_app_mobile/utils/geo_utils.dart';

/// Construit un WKB hexadécimal pour les tests.
class _Wkb {
  final BytesBuilder _b = BytesBuilder();
  final Endian ordre;

  _Wkb(this.ordre);

  void octet(int v) => _b.addByte(v);

  void entier(int v) {
    final d = ByteData(4)..setUint32(0, v, ordre);
    _b.add(d.buffer.asUint8List());
  }

  void reel(double v) {
    final d = ByteData(8)..setFloat64(0, v, ordre);
    _b.add(d.buffer.asUint8List());
  }

  void entete(int type, {bool srid = false}) {
    octet(ordre == Endian.little ? 1 : 0);
    entier(srid ? (type | 0x20000000) : type);
    if (srid) entier(4326);
  }

  void anneau(List<List<double>> pts) {
    entier(pts.length);
    for (final p in pts) {
      for (final v in p) {
        reel(v);
      }
    }
  }

  String get hex => _b
      .toBytes()
      .map((o) => o.toRadixString(16).padLeft(2, '0'))
      .join()
      .toUpperCase();
}

const _carre = [
  [0.0, 0.0],
  [10.0, 0.0],
  [10.0, 10.0],
  [0.0, 10.0],
  [0.0, 0.0],
];

void main() {
  group('Ewkb', () {
    test('point PostGIS réel (église d\'Antananarivo)', () {
      expect(
        Ewkb.versWkt('0101000020E6100000E4F4F57CCDC447403D7FDAA84EEB32C0'),
        'POINT(47.537521 -18.919169)',
      );
    });

    test('polygone little-endian avec SRID et trou', () {
      final w = _Wkb(Endian.little)
        ..entete(3, srid: true)
        ..entier(2);
      // Deux anneaux : extérieur + trou
      w.entier(5);
      for (final p in _carre) {
        w
          ..reel(p[0])
          ..reel(p[1]);
      }
      w.entier(5);
      for (final p in [
        [4.0, 4.0],
        [6.0, 4.0],
        [6.0, 6.0],
        [4.0, 6.0],
        [4.0, 4.0],
      ]) {
        w
          ..reel(p[0])
          ..reel(p[1]);
      }
      final wkt = Ewkb.versWkt(w.hex)!;
      expect(wkt.startsWith('POLYGON(('), isTrue);
      final polys = GeoUtils.parsePolygons(w.hex)!;
      expect(polys, hasLength(1));
      expect(polys.first.trous, hasLength(1));
      expect(GeoUtils.contient(polys, const LatLng(2, 2)), isTrue);
      expect(GeoUtils.contient(polys, const LatLng(5, 5)), isFalse);
    });

    test('multipolygone big-endian avec Z', () {
      final w = _Wkb(Endian.big)
        ..octet(0)
        ..entier(6 | 0x80000000)
        ..entier(2);
      for (final decalage in [0.0, 20.0]) {
        w
          ..octet(0)
          ..entier(3 | 0x80000000)
          ..entier(1)
          ..entier(5);
        for (final p in _carre) {
          w
            ..reel(p[0] + decalage)
            ..reel(p[1] + decalage)
            ..reel(99);
        }
      }
      final polys = GeoUtils.parsePolygons(w.hex)!;
      expect(polys, hasLength(2));
      expect(GeoUtils.contient(polys, const LatLng(25, 25)), isTrue);
      expect(GeoUtils.contient(polys, const LatLng(15, 15)), isFalse);
    });

    test('GeoUtils.parsePoint lit directement l\'hexadécimal', () {
      final p = GeoUtils.parsePoint(
        '0101000020E61000005DF92CCF83CD47400B96EA025EF232C0',
      )!;
      expect(p.longitude, closeTo(47.605585, 1e-6));
      expect(p.latitude, closeTo(-18.946747, 1e-6));
    });

    test('entrées invalides -> null', () {
      for (final h in [
        null,
        '',
        'zz',
        '0101000020E6100000E4F4F57CCDC447403D7FDAA84EEB32', // tronqué
        '0101000020E6100000E4F4F57CCDC447403D7FDAA84EEB32C000', // en trop
        '010200000000000000', // LineString vide
      ]) {
        expect(Ewkb.versWkt(h), isNull, reason: '$h');
      }
    });
  });
}

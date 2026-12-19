import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../tool/postgres_vers_sqlite.dart';

const _sql = r"""
-- commentaire avec une apostrophe : l'accès; et un point-virgule
INSERT INTO public.role (nom, niveau, description) VALUES
('Évêque', 1, 'Chef d''un diocèse; ok'),
('Prêtre', 2, NULL);

INSERT INTO public.clerge (nom, prenom, telephone, role_id, etat) VALUES
('Compte import', NULL, NULL, 1, 1),
('RAKOTO', NULL, '+261 34 00 000 00', 2, 1),
('SUPPRIME', 'X', NULL, 2, -1);

INSERT INTO public.utilisateur (nom_utilisateur, mot_de_passe, actif, clerge_id) VALUES
('admin.import', '$2a$10$secretsecret', true, 1);

INSERT INTO public.diocese (nom, carte_qgis, responsable_id, etat) VALUES
('DIOSESY', NULL, 3, 1);

INSERT INTO public.region (nom, carte_qgis, diocese_id, responsable_id, etat) VALUES
('R1', NULL, 1, 2, 1),
('R-orpheline', NULL, 9, NULL, 1);

INSERT INTO public.district (nom, carte_qgis, region_id, etat) VALUES
('D1', NULL, 1, 1),
('D-de-region-ecartee', NULL, 2, 1);

INSERT INTO public.paroisse (nom, district_id, etat) VALUES ('P1', 1, 1);

INSERT INTO public.eglise (nom, adresse, localisation, historique, paroisse_id, responsable_id, etat) VALUES
('EEM Test', NULL, '0101000020E6100000E4F4F57CCDC447403D7FDAA84EEB32C0', 'ligne 1;
ligne 2 avec ''guillemets''', 1, 2, 1),
('Sans position', '  ', NULL, NULL, 1, NULL, 1),
('Hors Madagascar', NULL, 'POINT(-18.9 47.5)', NULL, 1, NULL, 1);

INSERT INTO public.horaire_culte (jour, libelle, debut, fin, eglise_id) VALUES
('Dimanche', 'Culte', '08:45:00', '11:00:00', 1),
(NULL, 'Sans jour', '08:00:00', '09:00:00', 1);

INSERT INTO public.type_ressource (nom) VALUES ('École');

INSERT INTO public.ressource (nom, type_id, eglise_id, etat) VALUES
('Collège libre', 1, NULL, 1),
('Collège rattaché', 1, 1, 1),
('Collège d''une église inconnue', 1, 77, 1);

INSERT INTO public.photo (url, type_entite, entite_id) VALUES
('https://example.com/a.jpg', 'clerge', 2),
('https://exemple.mg/b.jpg', 'eglise', 99),
('https://exemple.mg/c.jpg', 'eglise', 1);
""";

void main() {
  late ResultatConversion r;
  setUpAll(() => r = convertirSql(_sql));

  test('ids implicites (SERIAL) et colonnes SQLite seulement', () {
    expect(r.tables['role']!.map((l) => l['id']).toList(), [1, 2]);
    expect(r.tables['clerge']!.first.containsKey('etat'), isFalse);
  });

  test('utilisateur et mots de passe jamais exportés', () {
    expect(r.tables.containsKey('utilisateur'), isFalse);
    expect(jsonEncode(r.tables).contains('secretsecret'), isFalse);
  });

  test('compte technique et lignes etat = -1 écartés, ids conservés', () {
    final clerge = r.tables['clerge']!;
    expect(clerge, hasLength(1));
    expect(clerge.single['id'], 2);
    expect(clerge.single['nom'], 'RAKOTO');
    expect(clerge.single['prenom'], ''); // NOT NULL côté SQLite
  });

  test('responsable supprimé -> remis à vide, pas de ligne perdue', () {
    expect(r.tables['diocese']!.single['responsable_id'], isNull);
  });

  test('parent absent -> ligne écartée en cascade', () {
    expect(r.tables['region']!.map((l) => l['nom']).toList(), ['R1']);
    expect(r.tables['district']!.map((l) => l['nom']).toList(), ['D1']);
  });

  test('chaînes : apostrophes, ; et retours à la ligne', () {
    expect(r.tables['role']!.first['description'], "Chef d'un diocèse; ok");
    expect(
      r.tables['eglise']!.first['historique'],
      "ligne 1;\nligne 2 avec 'guillemets'",
    );
    expect(r.tables['eglise']![1]['adresse'], isNull); // espaces -> vide
  });

  test('géométrie EWKB -> WKT', () {
    expect(
      r.tables['eglise']!.first['localisation'],
      'POINT(47.537521 -18.919169)',
    );
  });

  test('coordonnées hors Madagascar signalées', () {
    expect(
      r.avertissements.any((a) => a.contains('hors de Madagascar')),
      isTrue,
    );
  });

  test('horaires : secondes retirées, ligne sans jour écartée', () {
    final h = r.tables['horaire_culte']!;
    expect(h, hasLength(1));
    expect(h.single['debut'], '08:45');
    expect(h.single['fin'], '11:00');
  });

  test('ressource facultativement rattachée à une église', () {
    final noms = r.tables['ressource']!.map((l) => l['nom']).toList();
    expect(noms, ['Collège libre', 'Collège rattaché']);
    expect(r.tables['ressource']!.first['eglise_id'], isNull);
  });

  test('photos : parent absent écarté, URL d\'exemple signalée', () {
    final urls = r.tables['photo']!.map((l) => l['url']).toList();
    expect(urls, ['https://example.com/a.jpg', 'https://exemple.mg/c.jpg']);
    expect(r.avertissements.any((a) => a.contains('example.com')), isTrue);
  });

  test('valeur SQL non gérée -> FormatException', () {
    expect(
      () => convertirSql(
        "INSERT INTO public.role (nom, niveau) VALUES (upper('x'), 1);",
      ),
      throwsA(isA<FormatException>()),
    );
  });

  test('empreinte stable et sensible au contenu', () {
    expect(empreinte('abc'), empreinte('abc'));
    expect(empreinte('abc'), isNot(empreinte('abd')));
  });
}

# Intégration PostgreSQL -> SQLite (sprint 4)

## Procédure

1. Exporter la base du back-office en SQL avec des `INSERT` (le script
   `data.sql` actuel convient ; sinon `pg_dump --data-only --column-inserts`).
2. Depuis la racine du projet Flutter :

       dart tool/postgres_vers_sqlite.dart data.sql

   Cela écrit `assets/data/aca_data.json` et affiche le rapport de contrôle
   (lignes lues/exportées, polygones, églises sans position, avertissements).
3. `flutter pub get`, puis **relancer complètement** l'application (un hot
   restart ne recharge pas les assets) : `flutter run`.
4. Au démarrage, l'application compare la version du fichier (empreinte du
   SQL) à celle stockée dans la table `meta` ; elle remplace les données
   métier en une transaction seulement si la version a changé.
   En debug, le résumé de l'import s'affiche dans la console.

## Règles de conversion

- Ids : conservés si présents dans le SQL, sinon attribués dans l'ordre
  d'insertion (comme les colonnes SERIAL).
- `etat = -1` (suppression logique) : ligne écartée, ainsi que ses
  dépendances (région d'un diocèse supprimé, etc.). Un responsable supprimé
  est simplement remis à vide.
- Comptes techniques (`admin.import`) : leur fiche clergé n'est pas exportée.
- Jamais exportés : `utilisateur` (mots de passe), `contribution`, `import_*`.
- Géométries PostGIS (EWKB hexadécimal) -> WKT, lisible par `GeoUtils`.
- Horaires : `08:45:00` -> `08:45`.

## Confidentialité

`assets/data/aca_data.json` et `data.sql` sont dans `.gitignore`. Le fichier
JSON contient les téléphones et e-mails du clergé : il est embarqué dans
l'APK. En version release sans ce fichier, l'application démarre sans
données (le jeu de test n'est plus injecté en release).

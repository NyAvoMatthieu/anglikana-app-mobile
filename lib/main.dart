// import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database/aca_repository.dart';
import 'database/database_helper.dart';
import 'database/donnees_test.dart';
import 'database/debug_qgis.dart';
import 'l10n/app_localizations.dart';
import 'models/diocese.dart';
import 'models/district.dart';
import 'models/eglise.dart';
import 'models/paroisse.dart';
import 'models/region.dart';
import 'models/ressource.dart';
import 'screens/carte_screen.dart';
import 'services/import_donnees_service.dart';
import 'services/offline_map_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final savedLanguage = preferences.getString('app_locale');
  final initialLocale = const {'fr', 'en', 'mg'}.contains(savedLanguage)
      ? Locale(savedLanguage!)
      : const Locale('mg');

  // Initialiser le service de cartes hors ligne.
  await OfflineMapService.initialise();

  // Ouvrir ou créer la base de données SQLite.
  await DatabaseHelper.instance.database;

  // Importer les données réelles exportées de PostgreSQL (assets/data/
  // aca_data.json, généré par tool/postgres_vers_sqlite.dart). L'import est
  // refait uniquement quand la version du fichier change.
  final resultatImport = await ImportDonneesService.importerSiNecessaire();

  // Sans données réelles, jeu de données de test (jamais en version release :
  // on n'affiche pas de fausses églises aux utilisateurs).
  if (!resultatImport.donneesReelles && !kReleaseMode) {
    await DonneesTest.insererSiVide();
  }

  // Charger les données de l'application.
  final dioceses = await AcaRepository.chargerDioceses();
  final regions = await AcaRepository.chargerRegions();
  final districts = await AcaRepository.chargerDistricts();
  final paroisses = await AcaRepository.chargerParoisses();
  final eglises = await AcaRepository.chargerEglises();
  final ressources = await AcaRepository.chargerRessources();

  if (kDebugMode) {
    debugPrint(resultatImport.resume());
    await DebugQgis.inspecter(); // inspecter les donnees QGIS
  }

  runApp(
    MyApp(
      dioceses: dioceses,
      regions: regions,
      districts: districts,
      paroisses: paroisses,
      eglises: eglises,
      ressources: ressources,
      preferences: preferences,
      initialLocale: initialLocale,
    ),
  );
}

class MyApp extends StatefulWidget {
  final List<Diocese> dioceses;
  final List<Region> regions;
  final List<District> districts;
  final List<Paroisse> paroisses;
  final List<Eglise> eglises;
  final List<Ressource> ressources;
  final SharedPreferences preferences;
  final Locale initialLocale;

  const MyApp({
    super.key,
    required this.dioceses,
    required this.regions,
    required this.districts,
    required this.paroisses,
    required this.eglises,
    required this.ressources,
    required this.preferences,
    required this.initialLocale,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale = widget.initialLocale;

  Future<void> _changerLangue(Locale locale) async {
    final saved = await widget.preferences.setString(
      'app_locale',
      locale.languageCode,
    );
    if (!saved) {
      throw StateError('La langue sélectionnée n’a pas pu être enregistrée.');
    }
    if (!mounted) return;
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ACA',
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        _MalagasyMaterialLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        _MalagasyCupertinoLocalizationsDelegate(),
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
      ),
      home: CarteScreen(
        dioceses: widget.dioceses,
        regions: widget.regions,
        districts: widget.districts,
        paroisses: widget.paroisses,
        eglises: widget.eglises,
        ressources: widget.ressources,
        locale: _locale,
        onLocaleChanged: _changerLangue,
      ),
    );
  }
}

// Flutter has no Malagasy Material/Cupertino translations. Keep app strings in
// Malagasy while using French for framework-provided labels and dialogs.
class _MalagasyMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _MalagasyMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'mg';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(
        locale.languageCode == 'mg' ? const Locale('fr') : locale,
      );

  @override
  bool shouldReload(_MalagasyMaterialLocalizationsDelegate old) => false;
}

class _MalagasyCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _MalagasyCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'mg';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(
        locale.languageCode == 'mg' ? const Locale('fr') : locale,
      );

  @override
  bool shouldReload(_MalagasyCupertinoLocalizationsDelegate old) => false;
}
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_mg.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('mg'),
  ];

  /// No description provided for @languageSelector.
  ///
  /// In mg, this message translates to:
  /// **'Hanova fiteny'**
  String get languageSelector;

  /// No description provided for @languageFrench.
  ///
  /// In mg, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// No description provided for @languageEnglish.
  ///
  /// In mg, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMalagasy.
  ///
  /// In mg, this message translates to:
  /// **'Malagasy'**
  String get languageMalagasy;

  /// No description provided for @languageSaveError.
  ///
  /// In mg, this message translates to:
  /// **'Tsy voatahiry ny fiteny voafidy.'**
  String get languageSaveError;

  /// No description provided for @mapTitle.
  ///
  /// In mg, this message translates to:
  /// **'Sarintany'**
  String get mapTitle;

  /// No description provided for @searchChurchHint.
  ///
  /// In mg, this message translates to:
  /// **'Hitady fiangonana...'**
  String get searchChurchHint;

  /// No description provided for @validateSearch.
  ///
  /// In mg, this message translates to:
  /// **'Hamarino ny fikarohana'**
  String get validateSearch;

  /// No description provided for @geographicFilters.
  ///
  /// In mg, this message translates to:
  /// **'Sivana ara-jeografia'**
  String get geographicFilters;

  /// No description provided for @hierarchySubtitle.
  ///
  /// In mg, this message translates to:
  /// **'Diosezy, faritra ary distrika'**
  String get hierarchySubtitle;

  /// No description provided for @diocese.
  ///
  /// In mg, this message translates to:
  /// **'Diosezy'**
  String get diocese;

  /// No description provided for @region.
  ///
  /// In mg, this message translates to:
  /// **'Faritra'**
  String get region;

  /// No description provided for @district.
  ///
  /// In mg, this message translates to:
  /// **'Distrika'**
  String get district;

  /// No description provided for @parish.
  ///
  /// In mg, this message translates to:
  /// **'Paroasy'**
  String get parish;

  /// No description provided for @nameOfDiocese.
  ///
  /// In mg, this message translates to:
  /// **'Anaran’ny diosezy'**
  String get nameOfDiocese;

  /// No description provided for @nameOfRegion.
  ///
  /// In mg, this message translates to:
  /// **'Anaran’ny faritra'**
  String get nameOfRegion;

  /// No description provided for @nameOfDistrict.
  ///
  /// In mg, this message translates to:
  /// **'Anaran’ny distrika'**
  String get nameOfDistrict;

  /// No description provided for @search.
  ///
  /// In mg, this message translates to:
  /// **'Hitady...'**
  String get search;

  /// No description provided for @all.
  ///
  /// In mg, this message translates to:
  /// **'Rehetra'**
  String get all;

  /// No description provided for @reset.
  ///
  /// In mg, this message translates to:
  /// **'Hamafa sivana'**
  String get reset;

  /// No description provided for @churchOutsidePolygon.
  ///
  /// In mg, this message translates to:
  /// **'{churchName} (ivelan’ny poligona)'**
  String churchOutsidePolygon(String churchName);

  /// No description provided for @oneChurchOutsidePolygon.
  ///
  /// In mg, this message translates to:
  /// **'Fiangonana 1 ivelan’ny poligona (volomboasary)'**
  String get oneChurchOutsidePolygon;

  /// No description provided for @manyChurchesOutsidePolygon.
  ///
  /// In mg, this message translates to:
  /// **'Fiangonana {count} ivelan’ny poligona (volomboasary)'**
  String manyChurchesOutsidePolygon(int count);

  /// No description provided for @invalidDiocesePolygon.
  ///
  /// In mg, this message translates to:
  /// **'Tsy manan-kery ny koordine an’ny poligona amin’ity diosezy ity.'**
  String get invalidDiocesePolygon;

  /// No description provided for @invalidRegionPolygon.
  ///
  /// In mg, this message translates to:
  /// **'Tsy manan-kery ny koordine an’ny poligona amin’ity faritra ity.'**
  String get invalidRegionPolygon;

  /// No description provided for @invalidDistrictPolygon.
  ///
  /// In mg, this message translates to:
  /// **'Tsy manan-kery ny koordine an’ny poligona amin’ity distrika ity.'**
  String get invalidDistrictPolygon;

  /// No description provided for @churchLoadError.
  ///
  /// In mg, this message translates to:
  /// **'Tsy afaka nampiditra ny mombamomba ity fiangonana ity.'**
  String get churchLoadError;

  /// No description provided for @responsibleSheetNotFound.
  ///
  /// In mg, this message translates to:
  /// **'Tsy hita ny mombamomba ny tompon’andraikitra.'**
  String get responsibleSheetNotFound;

  /// No description provided for @churchNotFound.
  ///
  /// In mg, this message translates to:
  /// **'Tsy hita ny fiangonana.'**
  String get churchNotFound;

  /// No description provided for @address.
  ///
  /// In mg, this message translates to:
  /// **'Adiresy'**
  String get address;

  /// No description provided for @location.
  ///
  /// In mg, this message translates to:
  /// **'Toerana'**
  String get location;

  /// No description provided for @openInMaps.
  ///
  /// In mg, this message translates to:
  /// **'Sokafy amin’ny Sarintany'**
  String get openInMaps;

  /// No description provided for @history.
  ///
  /// In mg, this message translates to:
  /// **'Tantara'**
  String get history;

  /// No description provided for @facebookPage.
  ///
  /// In mg, this message translates to:
  /// **'Pejy Facebook'**
  String get facebookPage;

  /// No description provided for @openPage.
  ///
  /// In mg, this message translates to:
  /// **'Sokafy ny pejy'**
  String get openPage;

  /// No description provided for @responsible.
  ///
  /// In mg, this message translates to:
  /// **'Tompon’andraikitra'**
  String get responsible;

  /// No description provided for @viewProfile.
  ///
  /// In mg, this message translates to:
  /// **'Jereo ny mombamomba'**
  String get viewProfile;

  /// No description provided for @photos.
  ///
  /// In mg, this message translates to:
  /// **'Sary'**
  String get photos;

  /// No description provided for @noPhotos.
  ///
  /// In mg, this message translates to:
  /// **'Tsy misy sary.'**
  String get noPhotos;

  /// No description provided for @worshipTimes.
  ///
  /// In mg, this message translates to:
  /// **'Fotoam-pivavahana'**
  String get worshipTimes;

  /// No description provided for @noWorshipTimes.
  ///
  /// In mg, this message translates to:
  /// **'Tsy misy ora voasoratra.'**
  String get noWorshipTimes;

  /// No description provided for @worship.
  ///
  /// In mg, this message translates to:
  /// **'Fotoam-pivavahana'**
  String get worship;

  /// No description provided for @unknown.
  ///
  /// In mg, this message translates to:
  /// **'-'**
  String get unknown;

  /// No description provided for @phoneNotProvided.
  ///
  /// In mg, this message translates to:
  /// **'Tsy nomena ny laharan-telefaonina'**
  String get phoneNotProvided;

  /// No description provided for @call.
  ///
  /// In mg, this message translates to:
  /// **'Antsoy'**
  String get call;

  /// No description provided for @emailNotProvided.
  ///
  /// In mg, this message translates to:
  /// **'Tsy nomena ny adiresy mailaka'**
  String get emailNotProvided;

  /// No description provided for @writeEmail.
  ///
  /// In mg, this message translates to:
  /// **'Handefa mailaka'**
  String get writeEmail;

  /// No description provided for @responsibleChurch.
  ///
  /// In mg, this message translates to:
  /// **'Tompon’andraikitra amin’ny fiangonana'**
  String get responsibleChurch;

  /// No description provided for @responsibleChurches.
  ///
  /// In mg, this message translates to:
  /// **'Tompon’andraikitra amin’ny fiangonana'**
  String get responsibleChurches;

  /// No description provided for @openLinkError.
  ///
  /// In mg, this message translates to:
  /// **'Tsy afaka nanokatra ity rohy ity.'**
  String get openLinkError;

  /// No description provided for @photoCounter.
  ///
  /// In mg, this message translates to:
  /// **'{current} / {total}'**
  String photoCounter(int current, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'mg'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'mg':
      return AppLocalizationsMg();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

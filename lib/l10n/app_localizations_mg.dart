// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malagasy (`mg`).
class AppLocalizationsMg extends AppLocalizations {
  AppLocalizationsMg([String locale = 'mg']) : super(locale);

  @override
  String get languageSelector => 'Hanova fiteny';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalagasy => 'Malagasy';

  @override
  String get languageSaveError => 'Tsy voatahiry ny fiteny voafidy.';

  @override
  String get mapTitle => 'Sarintany';

  @override
  String get searchChurchHint => 'Hitady fiangonana...';

  @override
  String get validateSearch => 'Hamarino ny fikarohana';

  @override
  String get geographicFilters => 'Sivana ara-jeografia';

  @override
  String get hierarchySubtitle => 'Diosezy, faritra ary distrika';

  @override
  String get diocese => 'Diosezy';

  @override
  String get region => 'Faritra';

  @override
  String get district => 'Distrika';

  @override
  String get parish => 'Paroasy';

  @override
  String get nameOfDiocese => 'Anaran’ny diosezy';

  @override
  String get nameOfRegion => 'Anaran’ny faritra';

  @override
  String get nameOfDistrict => 'Anaran’ny distrika';

  @override
  String get search => 'Hitady...';

  @override
  String get all => 'Rehetra';

  @override
  String get reset => 'Hamafa sivana';

  @override
  String churchOutsidePolygon(String churchName) {
    return '$churchName (ivelan’ny poligona)';
  }

  @override
  String get oneChurchOutsidePolygon =>
      'Fiangonana 1 ivelan’ny poligona (volomboasary)';

  @override
  String manyChurchesOutsidePolygon(int count) {
    return 'Fiangonana $count ivelan’ny poligona (volomboasary)';
  }

  @override
  String get invalidDiocesePolygon =>
      'Tsy manan-kery ny koordine an’ny poligona amin’ity diosezy ity.';

  @override
  String get invalidRegionPolygon =>
      'Tsy manan-kery ny koordine an’ny poligona amin’ity faritra ity.';

  @override
  String get invalidDistrictPolygon =>
      'Tsy manan-kery ny koordine an’ny poligona amin’ity distrika ity.';

  @override
  String get churchLoadError =>
      'Tsy afaka nampiditra ny mombamomba ity fiangonana ity.';

  @override
  String get responsibleSheetNotFound =>
      'Tsy hita ny mombamomba ny tompon’andraikitra.';

  @override
  String get churchNotFound => 'Tsy hita ny fiangonana.';

  @override
  String get address => 'Adiresy';

  @override
  String get location => 'Toerana';

  @override
  String get openInMaps => 'Sokafy amin’ny Sarintany';

  @override
  String get history => 'Tantara';

  @override
  String get facebookPage => 'Pejy Facebook';

  @override
  String get openPage => 'Sokafy ny pejy';

  @override
  String get responsible => 'Tompon’andraikitra';

  @override
  String get viewProfile => 'Jereo ny mombamomba';

  @override
  String get photos => 'Sary';

  @override
  String get noPhotos => 'Tsy misy sary.';

  @override
  String get worshipTimes => 'Fotoam-pivavahana';

  @override
  String get noWorshipTimes => 'Tsy misy ora voasoratra.';

  @override
  String get worship => 'Fotoam-pivavahana';

  @override
  String get unknown => '-';

  @override
  String get phoneNotProvided => 'Tsy nomena ny laharan-telefaonina';

  @override
  String get call => 'Antsoy';

  @override
  String get emailNotProvided => 'Tsy nomena ny adiresy mailaka';

  @override
  String get writeEmail => 'Handefa mailaka';

  @override
  String get responsibleChurch => 'Tompon’andraikitra amin’ny fiangonana';

  @override
  String get responsibleChurches => 'Tompon’andraikitra amin’ny fiangonana';

  @override
  String get openLinkError => 'Tsy afaka nanokatra ity rohy ity.';

  @override
  String photoCounter(int current, int total) {
    return '$current / $total';
  }
}

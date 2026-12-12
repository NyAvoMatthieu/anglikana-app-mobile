// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get languageSelector => 'Choisir la langue';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalagasy => 'Malagasy';

  @override
  String get languageSaveError =>
      'La langue sélectionnée n’a pas pu être enregistrée.';

  @override
  String get mapTitle => 'Carte';

  @override
  String get searchChurchHint => 'Rechercher une église...';

  @override
  String get validateSearch => 'Valider la recherche';

  @override
  String get geographicFilters => 'Filtres géographiques';

  @override
  String get hierarchySubtitle => 'Diocèse, région et district';

  @override
  String get diocese => 'Diocèse';

  @override
  String get region => 'Région';

  @override
  String get district => 'District';

  @override
  String get parish => 'Paroisse';

  @override
  String get nameOfDiocese => 'Nom du diocèse';

  @override
  String get nameOfRegion => 'Nom de la région';

  @override
  String get nameOfDistrict => 'Nom du district';

  @override
  String get search => 'Rechercher...';

  @override
  String get all => 'Tous';

  @override
  String get reset => 'Réinitialiser';

  @override
  String churchOutsidePolygon(String churchName) {
    return '$churchName (hors du polygone)';
  }

  @override
  String get oneChurchOutsidePolygon => '1 église hors du polygone (en orange)';

  @override
  String manyChurchesOutsidePolygon(int count) {
    return '$count églises hors du polygone (en orange)';
  }

  @override
  String get invalidDiocesePolygon =>
      'Les coordonnées du polygone de ce diocèse sont invalides.';

  @override
  String get invalidRegionPolygon =>
      'Les coordonnées du polygone de cette région sont invalides.';

  @override
  String get invalidDistrictPolygon =>
      'Les coordonnées du polygone de ce district sont invalides.';

  @override
  String get churchLoadError => 'Impossible de charger cette église.';

  @override
  String get responsibleSheetNotFound => 'Fiche du responsable introuvable.';

  @override
  String get churchNotFound => 'Église introuvable.';

  @override
  String get address => 'Adresse';

  @override
  String get location => 'Localisation';

  @override
  String get openInMaps => 'Ouvrir dans Cartes';

  @override
  String get history => 'Historique';

  @override
  String get facebookPage => 'Page Facebook';

  @override
  String get openPage => 'Ouvrir la page';

  @override
  String get responsible => 'Responsable';

  @override
  String get viewProfile => 'Voir la fiche';

  @override
  String get photos => 'Photos';

  @override
  String get noPhotos => 'Aucune photo disponible.';

  @override
  String get worshipTimes => 'Horaires de culte';

  @override
  String get noWorshipTimes => 'Aucun horaire renseigné.';

  @override
  String get worship => 'Culte';

  @override
  String get unknown => '-';

  @override
  String get phoneNotProvided => 'Téléphone non renseigné';

  @override
  String get call => 'Appeler';

  @override
  String get emailNotProvided => 'E-mail non renseigné';

  @override
  String get writeEmail => 'Écrire';

  @override
  String get responsibleChurch => 'Responsable de l’église';

  @override
  String get responsibleChurches => 'Responsable des églises';

  @override
  String get openLinkError => 'Impossible d’ouvrir ce lien.';

  @override
  String photoCounter(int current, int total) {
    return '$current / $total';
  }
}

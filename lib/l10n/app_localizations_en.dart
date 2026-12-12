// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageSelector => 'Choose language';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalagasy => 'Malagasy';

  @override
  String get languageSaveError => 'Could not save the selected language.';

  @override
  String get mapTitle => 'Map';

  @override
  String get searchChurchHint => 'Search for a church...';

  @override
  String get validateSearch => 'Submit search';

  @override
  String get geographicFilters => 'Geographic filters';

  @override
  String get hierarchySubtitle => 'Diocese, region and district';

  @override
  String get diocese => 'Diocese';

  @override
  String get region => 'Region';

  @override
  String get district => 'District';

  @override
  String get parish => 'Parish';

  @override
  String get nameOfDiocese => 'Diocese name';

  @override
  String get nameOfRegion => 'Region name';

  @override
  String get nameOfDistrict => 'District name';

  @override
  String get search => 'Search...';

  @override
  String get all => 'All';

  @override
  String get reset => 'Reset';

  @override
  String churchOutsidePolygon(String churchName) {
    return '$churchName (outside polygon)';
  }

  @override
  String get oneChurchOutsidePolygon => '1 church outside the polygon (orange)';

  @override
  String manyChurchesOutsidePolygon(int count) {
    return '$count churches outside the polygon (orange)';
  }

  @override
  String get invalidDiocesePolygon =>
      'The polygon coordinates for this diocese are invalid.';

  @override
  String get invalidRegionPolygon =>
      'The polygon coordinates for this region are invalid.';

  @override
  String get invalidDistrictPolygon =>
      'The polygon coordinates for this district are invalid.';

  @override
  String get churchLoadError => 'Could not load this church.';

  @override
  String get responsibleSheetNotFound =>
      'The responsible person\'s profile was not found.';

  @override
  String get churchNotFound => 'Church not found.';

  @override
  String get address => 'Address';

  @override
  String get location => 'Location';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get history => 'History';

  @override
  String get facebookPage => 'Facebook page';

  @override
  String get openPage => 'Open page';

  @override
  String get responsible => 'Responsible';

  @override
  String get viewProfile => 'View profile';

  @override
  String get photos => 'Photos';

  @override
  String get noPhotos => 'No photos available.';

  @override
  String get worshipTimes => 'Worship times';

  @override
  String get noWorshipTimes => 'No times have been provided.';

  @override
  String get worship => 'Worship service';

  @override
  String get unknown => '-';

  @override
  String get phoneNotProvided => 'Phone number not provided';

  @override
  String get call => 'Call';

  @override
  String get emailNotProvided => 'Email not provided';

  @override
  String get writeEmail => 'Write';

  @override
  String get responsibleChurch => 'Church overseen';

  @override
  String get responsibleChurches => 'Churches overseen';

  @override
  String get openLinkError => 'Could not open this link.';

  @override
  String photoCounter(int current, int total) {
    return '$current / $total';
  }
}

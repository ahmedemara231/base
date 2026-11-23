abstract class GenerateConstants {
  //print_colors
  static const String blueColorCode = '\x1B[34m';
  static const String orangeColorCode = '\x1B[33m';
  static const String redColorCode = '\x1B[31m';
  static const String greenColorCode = '\x1B[32m';
  static const String resetColorCode = '\x1B[0m';
  //generate_strings
  static const List<String> translationPackageRoots = ['.'];

  static Iterable<TranslationTarget> get translationTargets =>
      translationPackageRoots.map(TranslationTarget.new);

  static const String langJsonAssetFilePath = 'assets/translations/lang.json';
  static const String langEnJsonAssetFilePath = 'assets/translations/en.json';
  static const String langArJsonAssetFilePath = 'assets/translations/ar.json';
  static const String outputStringsFilePath =
      'lib/config/language/locale_keys.g.dart';
  //generate_features
  static const String projectFeaturesPath = 'lib/features';
  static const String requestsAssetsPath = 'assets/requests';
}

class TranslationTarget {
  final String packageRoot;

  const TranslationTarget(this.packageRoot);

  String get langJsonAssetFilePath =>
      '$packageRoot/assets/translations/lang.json';

  String get langEnJsonAssetFilePath =>
      '$packageRoot/assets/translations/en.json';

  String get langArJsonAssetFilePath =>
      '$packageRoot/assets/translations/ar.json';

  String get outputStringsFilePath =>
      '$packageRoot/lib/config/language/locale_keys.g.dart';
}

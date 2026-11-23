part of 'config_imports.dart';

final GetIt injector = GetIt.instance;

class ConstantManager {
  static const String bundleId = 'com.example.base';
  static const String devBundleId = 'com.example.base.dev';
  static const String appName = 'Base';
  static const String defaultAvatar = '';
  static const String fontFamily = 'Tajawal';
  static const String riyalFontFamily = 'Riyal';
  static const String projectName = 'Base';
  static const int splashTimer = 3000;
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  static const int paginationFirstPage = 1;
  static const int paginationPageSize = 10;
  static const String emptyText = '';
  static const int zero = 0;
  static const double zeroAsDouble = 0.0;
  static const int pinCodeFieldsCount = 4;
  static const int maxLines = 4;
  static const double snackbarElevation = 4;
  static const int snackbarDuration = 4;
  static const int connectTimeoutDuration = 120;
  static const int sendTimeoutDuration = 120;
  static const Duration uploadSendTimeout = Duration(minutes: 5);
  static const int recieveTimeoutDuration = 120;
  static const double customImageSliderAsepctRatio = 3;
  static const String ar = 'ar';
  static const String en = 'en';
  static const String arabic = 'العربية';
  static const String english = 'English';
  static String saudiArabCountryCode =
      Languages.currentLanguage.languageCode == 'ar' ? '966+' : '+966';
  static const int pgSize = 10;
  static String platform = Platform.isAndroid ? 'android' : 'ios';
  static const int pgFirst = 1;
  static const double cardElevation = 1;
  static const int rateCount = 5;
  static const double minRateCount = 1;
  static BorderRadius buttonBorderRadius = BorderRadius.circular(40.r);
  static double buttonBorderRadiusNumber = 10.r;
}

class CacheConstant {
  static const String onBoardingSubmission = "onBoardingSubmission";
  static const String isLoggedIn = "isLoggedIn";
  static const String lastSeenWhatsNewVersion = "lastSeenWhatsNewVersion";
}

final class RemoteConfigValues {
  static String _minAppVersion = '';

  static String get minAppVersion => _minAppVersion;

  static void setMinAppVersion(String value) => _minAppVersion = value;
}

class Styles {
  static TextStyle bold16 = TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.bold,
    fontFamily: ConstantManager.fontFamily,
  );
}

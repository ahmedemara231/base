import 'package:base/core/widgets/default_bottom_sheet.dart';
import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/language/languages.dart';
import '../../config/language/locale_keys.g.dart';
import '../../config/res/config_imports.dart';
import '../../generated/assets.dart';
import '../extensions/padding_extension.dart';
import '../navigation/navigator.dart';
import '../widgets/app_bottom_sheet.dart';
import '../widgets/custom_loading.dart';
import '../widgets/toast_messages/toast_message.dart';
import '../shared/base_state.dart';
import 'permission_handler/handler.dart';
import 'permission_handler/model.dart';
part 'core_media_picker.dart';

enum AppFlavor { dev, production, none }

extension Check on AppFlavor {
  bool get isDev => this == AppFlavor.dev;
  bool get isProduction => this == AppFlavor.production;
}

class Helpers {
  static String get formatedDataTime => DateFormat(
    'EEEE, dd MMMM yyyy - hh:mm a',
    'en_US',
  ).format(DateTime.now());
  static String get getBundleId {
    if (currentFlavor.isDev) {
      return ConstantManager.devBundleId;
    }
    return ConstantManager.bundleId;
  }

  static AppFlavor currentFlavor = AppFlavor.none;
  static Future<void> get getCurrentFlavor async {
    // Flutter's build flavor is also used by Firebase configuration. QA and
    // enterprise bundles can have a different package ID within that flavor.
    if (appFlavor == 'dev' || appFlavor == 'prod') {
      currentFlavor = appFlavor == 'dev' ? AppFlavor.dev : AppFlavor.production;
      return;
    }
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();

    log('info is ${packageInfo.packageName} ${packageInfo.appName}');
    switch (packageInfo.packageName) {
      case ConstantManager.devBundleId:
        currentFlavor = AppFlavor.dev;

      case ConstantManager.bundleId:
        currentFlavor = AppFlavor.production;

      default:
        currentFlavor = AppFlavor.none;
    }
  }

  static void showRestartSheet() async {
    AppBottomSheet.large(
      asyncCall: (context) async => await Phoenix.rebirth(context),
      btnTitle: LocaleKeys.updateAvailableUpdateNow,
      upperWidget: Assets.lottie.preparingSpaceLoading.lottie(package: null),
    );
  }

  static String get deviceType => Platform.isAndroid ? 'android' : 'ios';

  static Alignment get getAlignment {
    if (Languages.currentLanguage == Languages.arabic) {
      return Alignment.topRight;
    } else {
      return Alignment.topLeft;
    }
  }

  static void changeStatusbarColor({
    required Color statusBarColor,
    Brightness? statusBarIconBrightness,
  }) {
    return SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: statusBarColor,
        statusBarIconBrightness: statusBarIconBrightness ?? Brightness.dark,
        systemNavigationBarColor: AppColors.main,
      ),
    );
  }

  static Future<void> checkPermission(
    Permission permission, {
    required FutureOr<void> Function(Permission permission)? onGranted,
    required FutureOr<void> Function(Permission permission)? onDenied,
    FutureOr<void> Function(Permission permission)? onDeniedForever,
    FutureOr<void> Function(Permission permission)? onLimited,
    bool openSettingsOnPermanentDenial = false,
  }) async {
    await PermissionHandler().checkPermission(
      openSetting: openSettingsOnPermanentDenial,
      permissionManagerModel: PermissionModel(
        permissions: [permission],
        onGranted: onGranted,
        onDenied: onDenied,
        onDeniedForever: onDeniedForever ?? onDenied,
        onPermissionLimited: onLimited ?? onGranted,
      ),
    );
  }

  static Future<void> shareApp(String url, {Rect? sharePositionOrigin}) async {
    CustomLoading.showFullScreenLoading();
    try {
      final ShareParams params = ShareParams(
        uri: Uri.parse(url),
        sharePositionOrigin: sharePositionOrigin,
      );
      await SharePlus.instance.share(params);
    } finally {
      CustomLoading.hideFullScreenLoading();
    }
  }

  static String getDeviceType() {
    if (Platform.isIOS) {
      return 'ios';
    } else {
      return 'android';
    }
  }

  static String showByLang({required String ar, required String en}) {
    if (Languages.currentLanguage.languageCode == 'ar') {
      return ar;
    } else {
      return en;
    }
  }
}

class CropAspectRatioPresetCustom implements CropAspectRatioPresetData {
  @override
  (int, int)? get data => (324, 214);

  @override
  String get name => '324 x 214 (3:2) Customized';
}

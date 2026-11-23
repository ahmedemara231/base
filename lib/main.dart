import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'config/language/languages.dart';
import 'config/language/locale_keys.g.dart';
import 'core/helpers/cache_service.dart';
import 'core/local_db/objectbox_cache_service.dart';
import 'core/navigation/named_routes.dart';
import 'core/navigation/navigator.dart';
import 'core/shared/Functions/setup_service_locators.dart';
import 'core/shared/bloc_observer.dart';
import 'core/shared/user_cubit/user_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  await Future.wait([
    EasyLocalization.ensureInitialized(),
    CacheStorage.init(),
    ObjectBoxCacheService.init(),
  ]);
  setUpServiceLocator();
  await UserCubit.instance.init();
  runApp(const BaseApp());
}

class BaseApp extends StatelessWidget {
  const BaseApp({super.key});

  @override
  Widget build(BuildContext context) => EasyLocalization(
    supportedLocales: Languages.supportedLocales,
    path: Languages.translationsPath,
    fallbackLocale: Languages.english.locale,
    child: const _LocalizedApp(),
  );
}

class _LocalizedApp extends StatelessWidget {
  const _LocalizedApp();

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (context, child) => MaterialApp(
      navigatorKey: Go.navigatorKey,
      onGenerateTitle: (_) => LocaleKeys.baseStarter,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      initialRoute: NamedRoutes.home.routeName,
      routes: {NamedRoutes.home.routeName: (_) => const _BaseHome()},
    ),
  );
}

class _BaseHome extends StatelessWidget {
  const _BaseHome();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(LocaleKeys.baseStarter)),
    body: Center(
      child: SegmentedButton<Locale>(
        segments: [
          ButtonSegment(
            value: Languages.english.locale,
            label: Text(LocaleKeys.english),
          ),
          ButtonSegment(
            value: Languages.arabic.locale,
            label: Text(LocaleKeys.arabic),
          ),
        ],
        selected: {context.locale},
        onSelectionChanged: (selection) => context.setLocale(selection.single),
      ),
    ),
  );
}

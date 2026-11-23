import 'package:injectable/injectable.dart';

import '../../../config/res/config_imports.dart';
import '../user_cubit/user_cubit.dart';
import 'setup_service_locators.config.dart';

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
void setUpServiceLocator() {
  injector.init();
  injector.registerLazySingleton<UserCubit>(() => UserCubit());
}

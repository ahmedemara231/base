part of 'user_cubit.dart';

extension on UserCubit {
  Future<void> _finishLogout() async {
    injector<NetworkService>().removeToken();
    TransferProgressRegistry.clear();
    await Future.wait([
      CacheStorage.delete(_userKey),
      SecureStorage.delete(_tokenKey),
      ObjectBoxCacheService.clearAll(),
    ]);
  }
}

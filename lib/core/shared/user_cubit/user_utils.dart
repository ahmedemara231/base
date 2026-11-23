part of 'user_cubit.dart';

mixin UserUtils {
  Future<void> _saveUser(UserModel user) =>
      CacheStorage.write(_userKey, jsonEncode(user.toJson()));
}

import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/res/config_imports.dart';
import '../../helpers/cache_service.dart';
import '../../local_db/objectbox_cache_service.dart';
import '../../network/network_service.dart';
import '../../network/transfer_progress.dart';
import '../models/user_models/user_model.dart';

part 'user_cleanup.dart';
part 'user_state.dart';
part 'user_utils.dart';

const String _userKey = 'user';
const String _tokenKey = 'token';

class UserCubit extends Cubit<UserState> with UserUtils {
  UserCubit() : super(UserState.initial());

  Object? _sessionIdentity;
  Object? get sessionIdentity => _sessionIdentity;

  Future<void> _sessionWork = Future<void>.value();
  Future<void>? _logoutWork;
  bool _cleanupPending = false;

  bool get isLoggingOut => _logoutWork != null;
  Future<void> get logoutCompletion => _logoutWork ?? Future<void>.value();

  @override
  void emit(UserState state) {
    if (isClosed) return;
    if (state.userStatus == UserStatus.loggedOut) {
      _sessionIdentity = null;
    } else if (_sessionIdentity == null ||
        this.state.userModel.id != state.userModel.id) {
      _sessionIdentity = Object();
    }
    UserModel.currentUser = state.userStatus == UserStatus.loggedIn
        ? state.userModel
        : null;
    super.emit(state);
  }

  Future<void> setUserLoggedIn({
    required UserModel user,
    required String token,
  }) => _runInOrder(() async {
    if (isClosed) return;
    if (token.trim().isEmpty || user.id.isEmpty || user.id == '0') {
      throw ArgumentError('A user identity and token are required.');
    }
    final UserModel? current = UserModel.currentUser;
    if (_cleanupPending || (current != null && current.id != user.id)) {
      await _clearSession();
    }
    await _saveUser(user);
    await SecureStorage.write(_tokenKey, token);
    if (isClosed) return;
    injector<NetworkService>().setToken(token);
    _sessionIdentity = Object();
    emit(state.copyWith(userModel: user, userStatus: UserStatus.loggedIn));
  });

  void notifyExpired() {
    if (UserModel.currentUser == null || isLoggingOut) return;
    unawaited(
      logout().catchError((Object error, StackTrace stack) {
        if (!isClosed) addError(error, stack);
      }),
    );
  }

  Future<void> logout() {
    final Future<void>? pending = _logoutWork;
    if (pending != null) return pending;
    final Future<void> work = _runInOrder(_clearSession).whenComplete(() {
      _logoutWork = null;
    });
    _logoutWork = work;
    return work;
  }

  Future<void> updateUser(UserModel user) => _runInOrder(() async {
    if (isClosed || UserModel.currentUser?.id != user.id || _cleanupPending) {
      return;
    }
    await _saveUser(user);
    emit(state.copyWith(userModel: user));
  });

  Future<bool> init() => _runInOrder(() async {
    if (isClosed) return false;
    final Map<String, dynamic>? userMap = CacheStorage.read(
      _userKey,
      isDecoded: true,
    );
    final String? token = await SecureStorage.read(_tokenKey);
    final UserModel? cached = userMap == null
        ? null
        : UserModel.fromCacheJson(userMap);
    if (!_cleanupPending &&
        token != null &&
        token.trim().isNotEmpty &&
        cached != null &&
        cached.id.isNotEmpty &&
        cached.id != '0') {
      if (isClosed) return false;
      injector<NetworkService>().setToken(token);
      emit(state.copyWith(userModel: cached, userStatus: UserStatus.loggedIn));
      return true;
    }
    await _clearSession();
    return false;
  });

  Future<void> _clearSession() async {
    _cleanupPending = true;
    UserModel.currentUser = null;
    emit(UserState.initial());
    await _finishLogout();
    _cleanupPending = false;
  }

  Future<T> _runInOrder<T>(Future<T> Function() operation) {
    final Future<T> work = _sessionWork.then((_) => operation());
    _sessionWork = work.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return work;
  }

  UserModel get user => state.userModel;
  static UserCubit get instance => injector<UserCubit>();
  bool get isUserLoggedIn => state.userStatus == UserStatus.loggedIn;
}

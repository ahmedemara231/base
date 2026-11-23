import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:toastification/toastification.dart';

import '../../../config/language/locale_keys.g.dart';
import '../../navigation/navigator.dart';
import '../../shared/base_state.dart';
import '../toast_messages/toast_message.dart';

/// Reports device connection changes without probing a server or refreshing
/// any reads. Request failures remain the authority for API availability.
class ConnectionStatusListener extends StatefulWidget {
  const ConnectionStatusListener({
    super.key,
    required this.child,
    this.connectivity,
  });

  final Widget child;
  final Connectivity? connectivity;

  @override
  State<ConnectionStatusListener> createState() =>
      _ConnectionStatusListenerState();
}

class _ConnectionStatusListenerState extends State<ConnectionStatusListener>
    with WidgetsBindingObserver {
  late final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  ToastificationItem? _toast;
  bool? _connected;
  bool? _announced;
  bool _scheduled = false;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connectivity = widget.connectivity ?? Connectivity();
    _subscription = _connectivity.onConnectivityChanged.listen(
      _update,
      onError: (Object _) {},
    );
    unawaited(_check());
  }

  Future<void> _check() async {
    final revision = ++_revision;
    try {
      final result = await _connectivity.checkConnectivity();
      if (mounted && revision == _revision) _update(result);
    } catch (_) {
      // An unavailable platform signal must not be reported as disconnection.
    }
  }

  void _update(List<ConnectivityResult> result) {
    if (!mounted) return;
    _revision++;
    final connected = result.any((value) => value != ConnectivityResult.none);
    if (_connected == null && connected) _announced = true;
    _connected = connected;
    _scheduleToast();
  }

  void _scheduleToast() {
    if (_scheduled || _connected == _announced) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || _connected == _announced) return;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
      if (Go.navigatorKey.currentState?.overlay == null) return;
      _announced = _connected;
      final previous = _toast;
      if (previous != null) {
        Toastification().dismiss(previous, showRemoveAnimation: false);
      }
      _toast = Messages.showToast(
        msg: _connected!
            ? LocaleKeys.theInternetConnectionIsRestored
            : LocaleKeys.checkInternet,
        status: _connected! ? BaseStatus.success : BaseStatus.error,
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_check());
  }

  @override
  void dispose() {
    _subscription?.cancel();
    final toast = _toast;
    if (toast != null) {
      Toastification().dismiss(toast, showRemoveAnimation: false);
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

import 'package:flutter/material.dart';
import '../widgets/custom_loading.dart';

/// Optional host for genuinely blocking work. Ordinary page reads do not use it.
class FullScreenLoadingManager extends StatelessWidget {
  const FullScreenLoadingManager({super.key, required this.child});
  final Widget child;
  static final ValueNotifier<int> _operations = ValueNotifier(0);

  static void show() => _operations.value++;
  static void hide() {
    if (_operations.value > 0) _operations.value--;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: _operations,
    child: child,
    builder: (context, operations, child) => PopScope(
      canPop: operations == 0,
      child: Stack(
        children: [
          ExcludeFocus(excluding: operations > 0, child: child!),
          if (operations > 0) ...[
            Positioned.fill(
              child: ModalBarrier(
                dismissible: false,
                color: Theme.of(
                  context,
                ).colorScheme.scrim.withValues(alpha: .24),
              ),
            ),
            const Positioned.fill(
              child: Center(child: CustomLoadingIndicator(size: 32)),
            ),
          ],
        ],
      ),
    ),
  );
}

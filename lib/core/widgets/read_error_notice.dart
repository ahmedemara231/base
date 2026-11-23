import 'package:flutter/material.dart';
import '../../config/language/locale_keys.g.dart';
import 'buttons/retry_button.dart';

/// Inline feedback for an independent read. Keeps the surrounding content and
/// the source message visible; retry calls the same read supplied by the feature.
class ReadErrorNotice extends StatelessWidget {
  const ReadErrorNotice({super.key, required this.message, this.onRefresh});

  final String? message;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = message?.trim();
    final notice = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 22,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text == null || text.isEmpty ? LocaleKeys.exceptionError : text,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
        ),
        child: LayoutBuilder(
          builder: (context, bounds) {
            if (onRefresh == null) return notice;
            if (bounds.maxWidth < 400 ||
                MediaQuery.textScalerOf(context).scale(14) > 20) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  notice,
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: RetryButton(onRetry: onRefresh!),
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: notice),
                const SizedBox(width: 16),
                RetryButton(onRetry: onRefresh!),
              ],
            );
          },
        ),
      ),
    );
  }
}

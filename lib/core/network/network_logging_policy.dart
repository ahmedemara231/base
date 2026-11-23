/// Shared transport metadata and header masking for network diagnostics.
abstract final class NetworkLoggingPolicy {
  /// These endpoints contain invitation credentials, private company records,
  /// or recovery copies of those records. Suppress the entire exchange, including
  /// error messages and URLs, without changing transport or recovery behavior.
  static bool suppressPayloads(String path) {
    final segments = Uri.tryParse(path)?.pathSegments ?? const <String>[];
    return segments.any(
      (segment) =>
          segment.contains('virtual-tour') ||
          segment == 'property-captures' ||
          segment == 'capture-sessions' ||
          segment == 'security' ||
          segment == 'decision-notebook' ||
          segment == 'terms-proposals' ||
          segment == 'amendments' ||
          segment == 'renewals' ||
          segment == 'payment-extension-requests' ||
          segment == 'rental-interests' ||
          segment == 'email-change' ||
          segment == 'billing' ||
          segment == 'payment-attempts' ||
          segment == 'rent-invoices' ||
          segment == 'owner-payment-profile' ||
          segment == 'owner-payables' ||
          segment == 'payouts' ||
          segment == 'refund-requests' ||
          segment == 'operation-recovery' ||
          segment == 'rental-documents' ||
          segment == 'rental-cases' ||
          segment == 'rental-statements' ||
          segment == 'companies' ||
          segment == 'account-contexts' ||
          segment.startsWith('company-') ||
          segment.startsWith('residential-') ||
          segment == 'portfolio-offers' ||
          segment == 'rental-operations' ||
          segment == 'reviews' ||
          segment.startsWith('housing-tender') ||
          segment == 'housing-bids' ||
          segment == 'housing-packages' ||
          segment == 'advanced-executions' ||
          segment == 'living-labs' ||
          segment.startsWith('housing-scenario') ||
          segment.startsWith('asset-passport') ||
          segment == 'asset-items' ||
          segment == 'asset-spaces' ||
          segment.startsWith('asset-analysis') ||
          segment.startsWith('asset-pattern') ||
          segment.startsWith('asset-shared') ||
          segment.startsWith('asset-warrant') ||
          segment == 'move-intents' ||
          segment == 'move-planning-context' ||
          segment.startsWith('transition-') ||
          segment == 'reputation-grants',
    );
  }

  static Map<String, dynamic> safeHeaders(Map<String, dynamic> headers) => {
    for (final entry in headers.entries)
      entry.key: switch (entry.key.toLowerCase()) {
        'accept' || 'accept-language' || 'content-type' => entry.value,
        _ => '[redacted]',
      },
  };

  /// Bounded transport facts used in console summaries and stored diagnostics.
  static Map<String, Object?> metadata({
    required String method,
    int? statusCode,
  }) => {
    'method':
        const {
          'GET',
          'POST',
          'PUT',
          'PATCH',
          'DELETE',
          'HEAD',
          'OPTIONS',
        }.contains(method.toUpperCase())
        ? method.toUpperCase()
        : 'OTHER',
    if (statusCode != null) 'status_code': statusCode,
  };
}

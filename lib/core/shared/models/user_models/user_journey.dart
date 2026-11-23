import 'package:equatable/equatable.dart';

class UserSubscription extends Equatable {
  const UserSubscription({
    required this.id,
    required this.planId,
    required this.workspace,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    required this.invoiceId,
    this.organizationId = '',
    this.graceEndsAt,
  });

  factory UserSubscription.fromJson(Map<String, dynamic> json) =>
      UserSubscription(
        id: json['id']?.toString() ?? '',
        planId: json['plan_id']?.toString() ?? '',
        workspace: json['workspace']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        startsAt: DateTime.tryParse(json['starts_at']?.toString() ?? ''),
        endsAt: DateTime.tryParse(json['ends_at']?.toString() ?? ''),
        invoiceId: json['invoice_id']?.toString() ?? '',
        organizationId: json['organization_id']?.toString() ?? '',
        graceEndsAt: DateTime.tryParse(json['grace_ends_at']?.toString() ?? ''),
      );
  final String id, planId, workspace, status, invoiceId;
  final DateTime? startsAt, endsAt;
  final String organizationId;
  final DateTime? graceEndsAt;
  UserSubscription copyWith({
    String? id,
    String? planId,
    String? workspace,
    String? status,
    DateTime? startsAt,
    DateTime? endsAt,
    String? invoiceId,
    String? organizationId,
    DateTime? graceEndsAt,
  }) => UserSubscription(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    workspace: workspace ?? this.workspace,
    status: status ?? this.status,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    invoiceId: invoiceId ?? this.invoiceId,
    organizationId: organizationId ?? this.organizationId,
    graceEndsAt: graceEndsAt ?? this.graceEndsAt,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'plan_id': planId,
    'workspace': workspace,
    'status': status,
    'starts_at': startsAt?.toIso8601String(),
    'ends_at': endsAt?.toIso8601String(),
    'invoice_id': invoiceId,
    'organization_id': organizationId,
    'grace_ends_at': graceEndsAt?.toIso8601String(),
  };
  @override
  List<Object?> get props => [
    id,
    planId,
    workspace,
    status,
    startsAt,
    endsAt,
    invoiceId,
    organizationId,
    graceEndsAt,
  ];
}

/// Transitional access and actual purchased periods remain distinct.
class UserJourney extends Equatable {
  const UserJourney({
    this.isSubscribed = false,
    this.hasCompletedRegistration = false,
    this.availableWorkspaces = const [],
    this.tenantSubscription,
    this.ownerSubscription,
  });
  const UserJourney.initial() : this();

  factory UserJourney.fromJson(Map<String, dynamic> json) {
    final summary = json['subscription_summary'];
    UserSubscription? subscription(String workspace) {
      final value = summary is Map ? summary[workspace] : null;
      return value is Map
          ? UserSubscription.fromJson(Map<String, dynamic>.from(value))
          : null;
    }

    return UserJourney(
      isSubscribed: json['is_subscriped'] == true,
      hasCompletedRegistration: json['has_completed_registration'] == true,
      availableWorkspaces: json['available_workspaces'] is List
          ? List.unmodifiable(
              (json['available_workspaces'] as List).whereType<String>().where(
                (value) => value == 'tenant' || value == 'owner',
              ),
            )
          : const [],
      tenantSubscription: subscription('tenant'),
      ownerSubscription: subscription('owner'),
    );
  }
  final bool isSubscribed, hasCompletedRegistration;
  final List<String> availableWorkspaces;
  final UserSubscription? tenantSubscription, ownerSubscription;
  UserJourney copyWith({
    bool? isSubscribed,
    bool? hasCompletedRegistration,
    List<String>? availableWorkspaces,
    UserSubscription? tenantSubscription,
    UserSubscription? ownerSubscription,
    bool clearTenantSubscription = false,
    bool clearOwnerSubscription = false,
  }) => UserJourney(
    isSubscribed: isSubscribed ?? this.isSubscribed,
    hasCompletedRegistration:
        hasCompletedRegistration ?? this.hasCompletedRegistration,
    availableWorkspaces: availableWorkspaces ?? this.availableWorkspaces,
    tenantSubscription: clearTenantSubscription
        ? null
        : tenantSubscription ?? this.tenantSubscription,
    ownerSubscription: clearOwnerSubscription
        ? null
        : ownerSubscription ?? this.ownerSubscription,
  );
  Map<String, dynamic> toJson() => {
    'is_subscriped': isSubscribed,
    'has_completed_registration': hasCompletedRegistration,
    'available_workspaces': availableWorkspaces,
    'subscription_summary': {
      'tenant': tenantSubscription?.toJson(),
      'owner': ownerSubscription?.toJson(),
    },
  };
  @override
  List<Object?> get props => [
    isSubscribed,
    hasCompletedRegistration,
    availableWorkspaces,
    tenantSubscription,
    ownerSubscription,
  ];
}

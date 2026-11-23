import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'user_journey.dart';
import 'user_category.dart';
import 'normal/normal_user.dart';
import 'student/student.dart';
import 'company/company_user.dart';

export 'user_category.dart';
export 'normal/normal_user.dart';
export 'student/student.dart';
export 'company/company_user.dart';

class UserModel extends Equatable {
  /// Explicit development opt-in only. Profile/release builds always preserve
  /// the server's verification result, even if a developer define is supplied.
  static const bool bypassVerification =
      kDebugMode &&
      bool.fromEnvironment('SOKOUN_BYPASS_VERIFICATION', defaultValue: false);

  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isVerified;
  final UserJourney journey;

  /// Presentation context only. Membership, spending and signing are server-owned.
  final UserCategory category;
  final String studentProfileId;
  final int companyMembershipCount;
  bool get isSubscribed => journey.isSubscribed;

  /// Legacy server metadata, never an authorization or workspace selection.
  final String type;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.isVerified = bypassVerification,
    this.type = '',
    this.journey = const UserJourney.initial(),
    this.category = UserCategory.normal,
    this.studentProfileId = '',
    this.companyMembershipCount = 0,
  });

  factory UserModel.initial() =>
      const NormalUser(id: '0', name: '', phone: '', email: '');

  /// Authentication requires an authoritative identity, not an empty seed.
  factory UserModel.fromAuthenticatedJson(dynamic json) {
    if (json is! Map) {
      throw const FormatException('Invalid current user response data');
    }
    final UserModel user = UserModel.fromJson(Map<String, dynamic>.from(json));
    if (user.id.trim().isEmpty || user.id == '0') {
      throw const FormatException('Missing authenticated account ID');
    }
    return user;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final UserModel common = UserModel(
      id: json['id']?.toString() ?? '',
      name: json['full_name']?.toString() ?? '',
      phone: json['phone_number']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      isVerified: bypassVerification || json['is_verified'] == true,
      type: json['type']?.toString() ?? '',
      journey: UserJourney.fromJson(json),
      category: UserCategory.fromValue(json['account_kind']),
      studentProfileId: json['student_profile_id']?.toString() ?? '',
      companyMembershipCount:
          int.tryParse(json['company_membership_count']?.toString() ?? '') ?? 0,
    );
    return common._typed();
  }

  /// The persisted session has its own schema, written by [toJson].
  /// Keep historical device sessions readable without accepting aliases on HTTP.
  factory UserModel.fromCacheJson(Map<String, dynamic> json) =>
      UserModel.fromJson({
        ...json,
        'full_name': json['name'],
        'phone_number': json['phone'],
      });

  /// profiles/my-account/ has a user card and separate account details.
  factory UserModel.fromAccountJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : <String, dynamic>{};
    final details = json['account_details'] is Map
        ? Map<String, dynamic>.from(json['account_details'] as Map)
        : <String, dynamic>{};
    return UserModel.fromJson({...user, 'email': details['email']});
  }

  UserModel _typed() => switch (category) {
    UserCategory.normal => NormalUser.fromUser(this),
    UserCategory.student => Student.fromUser(this),
    UserCategory.company => CompanyUser.fromUser(this),
    UserCategory.unknown => this,
  };

  UserModel copyWith({
    String? name,
    String? phone,
    String? email,
    bool? isVerified,
    UserJourney? journey,
  }) => UserModel(
    id: id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    isVerified: isVerified ?? this.isVerified,
    type: type,
    journey: journey ?? this.journey,
    category: category,
    studentProfileId: studentProfileId,
    companyMembershipCount: companyMembershipCount,
  )._typed();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'is_verified': isVerified,
    'type': type,
    'account_kind': category.value,
    'student_profile_id': studentProfileId,
    'company_membership_count': companyMembershipCount,
    ...journey.toJson(),
  };

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    email,
    isVerified,
    type,
    journey,
    category,
    studentProfileId,
    companyMembershipCount,
  ];

  // Legacy callers may still construct UserModel directly. A parsed NormalUser
  // with the same identity and metadata must remain equal to that value.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          id == other.id &&
          name == other.name &&
          phone == other.phone &&
          email == other.email &&
          isVerified == other.isVerified &&
          type == other.type &&
          journey == other.journey &&
          category == other.category &&
          studentProfileId == other.studentProfileId &&
          companyMembershipCount == other.companyMembershipCount;

  @override
  int get hashCode => Object.hashAll(props);

  static bool get isAuthenticated => currentUser != null;

  /// Authenticated in-memory identity. Persisted profiles are restoration input only.
  static UserModel? currentUser;
}

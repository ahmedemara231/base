import 'user_model.dart';
import 'user_journey.dart';

class TenantModel extends UserModel {
  const TenantModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    required super.type,
    super.isVerified,
    super.journey,
  });

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    final user = UserModel.fromJson(json);
    return TenantModel(
      id: user.id,
      name: user.name,
      phone: user.phone,
      email: user.email,
      type: user.type,
      isVerified: user.isVerified,
      journey: user.journey,
    );
  }

  @override
  TenantModel copyWith({
    String? name,
    String? phone,
    String? email,
    bool? isVerified,
    UserJourney? journey,
  }) => TenantModel(
    id: id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    type: type,
    isVerified: isVerified ?? this.isVerified,
    journey: journey ?? this.journey,
  );
}

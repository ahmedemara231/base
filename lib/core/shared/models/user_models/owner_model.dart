import 'user_model.dart';
import 'user_journey.dart';

class OwnerModel extends UserModel {
  const OwnerModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    required super.type,
    super.isVerified,
    super.journey,
  });

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    final user = UserModel.fromJson(json);
    return OwnerModel(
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
  OwnerModel copyWith({
    String? name,
    String? phone,
    String? email,
    bool? isVerified,
    UserJourney? journey,
  }) => OwnerModel(
    id: id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    type: type,
    isVerified: isVerified ?? this.isVerified,
    journey: journey ?? this.journey,
  );
}

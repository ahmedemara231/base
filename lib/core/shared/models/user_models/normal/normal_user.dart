import '../user_model.dart';
import '../user_journey.dart';

/// A personal account, independent of its owner or tenant workspace.
class NormalUser extends UserModel {
  const NormalUser({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    super.isVerified,
    super.type,
    super.journey,
    super.studentProfileId,
    super.companyMembershipCount,
  }) : super(category: UserCategory.normal);

  const NormalUser.initial()
    : this(
        id: '0',
        name: '',
        phone: '',
        email: '',
        journey: const UserJourney.initial(),
      );

  factory NormalUser.fromUser(UserModel user) => NormalUser(
    id: user.id,
    name: user.name,
    phone: user.phone,
    email: user.email,
    isVerified: user.isVerified,
    type: user.type,
    journey: user.journey,
    studentProfileId: user.studentProfileId,
    companyMembershipCount: user.companyMembershipCount,
  );
}

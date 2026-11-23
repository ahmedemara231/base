import '../user_model.dart';
import '../user_journey.dart';

/// A human with company membership, never the organization contractual party.
class CompanyUser extends UserModel {
  const CompanyUser({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    super.isVerified,
    super.type,
    super.journey,
    super.studentProfileId,
    super.companyMembershipCount,
  }) : super(category: UserCategory.company);

  const CompanyUser.initial()
    : this(
        id: '0',
        name: '',
        phone: '',
        email: '',
        journey: const UserJourney.initial(),
      );

  factory CompanyUser.fromUser(UserModel user) => CompanyUser(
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

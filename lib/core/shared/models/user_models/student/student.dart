import '../user_model.dart';
import '../user_journey.dart';

/// A person with an academic profile; enrollment verification stays separate.
class Student extends UserModel {
  const Student({
    required super.id,
    required super.name,
    required super.phone,
    required super.email,
    super.isVerified,
    super.type,
    super.journey,
    super.studentProfileId,
    super.companyMembershipCount,
  }) : super(category: UserCategory.student);

  const Student.initial()
    : this(
        id: '0',
        name: '',
        phone: '',
        email: '',
        journey: const UserJourney.initial(),
      );

  factory Student.fromUser(UserModel user) => Student(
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

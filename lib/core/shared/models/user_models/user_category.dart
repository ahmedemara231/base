/// Independent of owner/tenant workspace and of verification or permissions.
enum UserCategory {
  normal('normal'),
  student('student'),
  company('company'),
  unknown('unknown');

  const UserCategory(this.value);
  final String value;

  static UserCategory fromValue(Object? value) {
    if (value == null || value == '') {
      return normal; // Existing cached accounts.
    }
    return values.firstWhere(
      (item) => item.value == value,
      orElse: () => unknown,
    );
  }
}

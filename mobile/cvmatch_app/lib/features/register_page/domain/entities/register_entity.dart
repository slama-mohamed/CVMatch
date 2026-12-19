
class RegisterEntity {
  final String fullName;
  final String email;
  final String password;
  final String? phoneNumber;
  final String? location;
  final String? professionalTitle;

  RegisterEntity({
    required this.fullName,
    required this.email,
    required this.password,
    this.phoneNumber,
    this.location,
    this.professionalTitle,
  });
}

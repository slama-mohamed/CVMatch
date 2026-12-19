
class RegisterRequestModel {
  final String fullName;
  final String email;
  final String password;
  final String? phoneNumber;
  final String? location;
  final String? professionalTitle;

  RegisterRequestModel({
    required this.fullName,
    required this.email,
    required this.password,
    this.phoneNumber,
    this.location,
    this.professionalTitle,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber,
      'location': location,
      'professionalTitle': professionalTitle,
    };
  }
}

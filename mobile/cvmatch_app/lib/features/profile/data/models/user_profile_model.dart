
class UserProfileModel {
  final int userId;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? location;
  final String? professionalTitle;

  UserProfileModel({
    required this.userId,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.location,
    this.professionalTitle,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      userId: json['userId'],
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'],
      location: json['location'],
      professionalTitle: json['professionalTitle'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'location': location,
      'professionalTitle': professionalTitle,
    };
  }
}

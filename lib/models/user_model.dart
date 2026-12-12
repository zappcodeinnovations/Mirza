class UserModel {
  final String userId;
  final String username;
  final String firstName;
  final String lastName;
  final String companyName;
  final String email;
  final String mobileNumber;
  final String gender;
  final String dob;
  final String profilePicture;

  UserModel({
    required this.userId,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.companyName,
    required this.email,
    required this.mobileNumber,
    required this.gender,
    required this.dob,
    required this.profilePicture,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      companyName: json['company_name']?.toString() ?? json['org_name']?.toString() ?? json['client_company']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobileNumber: json['mobile_number']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      dob: json['dob']?.toString() ?? '',
      profilePicture: json['profile_picture']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'company_name': companyName,
      'email': email,
      'mobile_number': mobileNumber,
      'gender': gender,
      'dob': dob,
      'profile_picture': profilePicture,
    };
  }
}

class TokenModel {
  final String access;
  final String refresh;

  TokenModel({required this.access, required this.refresh});

  factory TokenModel.fromJson(Map<String, dynamic> json) {
    return TokenModel(
      access: json['access']?.toString() ?? '',
      refresh: json['refresh']?.toString() ?? '',
    );
  }
}

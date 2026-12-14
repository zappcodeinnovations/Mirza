import 'package:flutter_test/flutter_test.dart';
import 'package:mirzza/models/user_model.dart';

void main() {
  group('UserModel Unit Tests', () {
    test('Should correctly parse JSON with complete profile data', () {
      final json = {
        'user_id': '101',
        'username': 'rohit@example.com',
        'first_name': 'Rohit',
        'last_name': 'Bhondekar',
        'company_name': 'Zappkode Solutions',
        'email': 'rohit@example.com',
        'mobile_number': '+919876543210',
        'gender': 'Male',
        'dob': '1995-05-15',
        'profile_picture': '',
      };

      final user = UserModel.fromJson(json);

      expect(user.userId, '101');
      expect(user.firstName, 'Rohit');
      expect(user.lastName, 'Bhondekar');
      expect(user.companyName, 'Zappkode Solutions');
      expect(user.email, 'rohit@example.com');
      expect(user.mobileNumber, '+919876543210');
      expect(user.gender, 'Male');
    });

    test('Should handle missing optional profile fields gracefully', () {
      final json = {
        'email': 'newuser@example.com',
      };

      final user = UserModel.fromJson(json);

      expect(user.email, 'newuser@example.com');
      expect(user.firstName, '');
      expect(user.lastName, '');
      expect(user.companyName, '');
      expect(user.mobileNumber, '');
      expect(user.gender, '');
    });
  });
}

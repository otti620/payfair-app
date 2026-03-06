import 'package:flutter_test/flutter_test.dart';
import 'package:payfair/models/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('UserProfile & UserPrefs Tests', () {
    test('UserProfile initials should be correct', () {
      final user = UserProfile(
        firstName: 'Otti',
        lastName: 'Pius',
        phone: '08012345678',
        balance: 50000,
        accountNumber: '1234567890',
        referralCode: 'OTTI620',
      );

      expect(user.initials, equals('OP'));
    });

    test('UserProfile fullName should be correct', () {
      final user = UserProfile(
        firstName: 'Otti',
        lastName: 'Pius',
        phone: '08012345678',
        balance: 50000,
        accountNumber: '1234567890',
        referralCode: 'OTTI620',
      );

      expect(user.fullName, equals('Otti Pius'));
    });

    testWidgets('UserPrefs should persist login state',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});

      expect(await UserPrefs.isLoggedIn(), isFalse);

      await UserPrefs.setLoggedIn(true);
      expect(await UserPrefs.isLoggedIn(), isTrue);

      await UserPrefs.logout();
      expect(await UserPrefs.isLoggedIn(), isFalse);
    });

    testWidgets('UserPrefs should store and retrieve phone',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});

      const phone = '08123456789';
      await UserPrefs.savePhone(phone);

      expect(await UserPrefs.getPhone(), equals(phone));
    });
  });
}

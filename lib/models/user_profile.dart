import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final double balance;
  final String accountNumber;
  final String referralCode;
  final DateTime? birthday;
  final bool biometricsEnabled;

  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.balance,
    required this.accountNumber,
    required this.referralCode,
    this.birthday,
    this.biometricsEnabled = false,
  });

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName[0]}${lastName[0]}'.toUpperCase();

  bool get isBirthday {
    if (birthday == null) return false;
    final now = DateTime.now();
    return now.month == birthday!.month && now.day == birthday!.day;
  }
}

// Mock logged-in user (birthday set to today for demo)
final UserProfile mockUser = UserProfile(
  id: 'usr001',
  firstName: 'Otti',
  lastName: 'Emmanuel',
  phone: '08012345678',
  email: 'otti@payfair.ng',
  balance: 128750.00,
  accountNumber: '9087654321',
  referralCode: 'OTTI300',
  birthday: DateTime.now(), // Set to today for birthday demo
  biometricsEnabled: true,
);

class UserPrefs {
  static Future<bool> isLoggedIn() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('isLoggedIn') ?? false;
  }

  static Future<void> setLoggedIn(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('isLoggedIn', v);
  }

  static Future<bool> biometricsEnabled() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('biometrics') ?? false;
  }

  static Future<void> setBiometrics(bool v) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('biometrics', v);
  }

  static Future<bool> onboardingComplete() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('onboarding_done') ?? false;
  }

  static Future<void> setOnboardingComplete() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('onboarding_done', true);
  }

  static Future<String?> savedPhone() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('phone');
  }

  static Future<void> savePhone(String phone) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('phone', phone);
  }

  static Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('isLoggedIn', false);
  }
}

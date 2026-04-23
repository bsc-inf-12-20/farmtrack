// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FarmTrack Malawi';

  @override
  String get appSubtitle => 'Ministry of Agriculture · Farmer Portal';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody =>
      'You will need your phone number to sign back in.';

  @override
  String get cancel => 'Cancel';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get phoneHint => '+265 999 000 000';

  @override
  String get enterOtp => 'Enter verification code';

  @override
  String otpSentTo(String phone) {
    return 'A 6-digit code was sent to $phone';
  }

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Resend code';

  @override
  String get sendCode => 'Send Code';

  @override
  String get invalidPhone => 'Please enter a valid Malawi phone number.';

  @override
  String get invalidOtp => 'Incorrect code. Please try again.';

  @override
  String get helpLine => 'Need help? Call 0800 123 456 (toll-free)';

  @override
  String season(String season) {
    return 'Season $season · Planting Phase';
  }

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get myCoupons => 'My Coupons';

  @override
  String get findDealer => 'Find Dealer';

  @override
  String get myProfile => 'My Profile';

  @override
  String get help => 'Help';

  @override
  String get inputCoupons => 'Input Coupons';

  @override
  String get viewAll => 'View all →';

  @override
  String get total => 'Total';

  @override
  String get pending => 'Pending';

  @override
  String get redeemed => 'Redeemed';

  @override
  String get available => 'Available';

  @override
  String get registrationVerified => 'Registration Verified';

  @override
  String get registrationPending => 'Registration Pending';

  @override
  String farmDetails(String size) {
    return 'Farm size: $size ha · NID confirmed';
  }

  @override
  String get active => 'Active';

  @override
  String get nearbyDealers => 'Nearby Agro-Dealers';

  @override
  String get searchDealers => 'Search dealers...';

  @override
  String get tapToShowQr => 'Tap to show QR';

  @override
  String get couponWarning =>
      'This coupon can only be redeemed once. Do not share your QR code.';

  @override
  String showThisTo(String dealer) {
    return 'Show this QR code to: $dealer';
  }

  @override
  String get myProfileTitle => 'My Profile';

  @override
  String get district => 'District';

  @override
  String get village => 'Village';

  @override
  String get phone => 'Phone';

  @override
  String get farmSize => 'Farm Size';

  @override
  String hectares(String size) {
    return '$size hectares';
  }

  @override
  String get registrationStatus => 'Registration Status';

  @override
  String get offlineBanner => 'You are offline. Showing cached data.';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get helpAvailability => 'Available Mon–Fri, 7am–5pm';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get chichewa => 'Chichewa';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nyanja Chewa Chichewa (`ny`).
class AppLocalizationsNy extends AppLocalizations {
  AppLocalizationsNy([String locale = 'ny']) : super(locale);

  @override
  String get appName => 'FarmTrack Malawi';

  @override
  String get appSubtitle => 'Unduna wa Ulimi · Chipinda cha Mlimi';

  @override
  String get signIn => 'Lowani';

  @override
  String get signOut => 'Tulukani';

  @override
  String get signOutConfirmTitle => 'Mukufuna kutuluka?';

  @override
  String get signOutConfirmBody => 'Mufunika nambala yanu ya foni kulowanso.';

  @override
  String get cancel => 'Lekani';

  @override
  String get phoneNumber => 'Nambala ya Foni';

  @override
  String get phoneHint => '+265 999 000 000';

  @override
  String get enterOtp => 'Lowetsani nambala yotsimikizira';

  @override
  String otpSentTo(String phone) {
    return 'Nambala ya manambala 6 itumizidwa ku $phone';
  }

  @override
  String get verify => 'Tsimikizani';

  @override
  String get resendCode => 'Tumizaninso nambala';

  @override
  String get sendCode => 'Tumizani Nambala';

  @override
  String get invalidPhone => 'Lowetsani nambala yabwino ya foni ya Malawi.';

  @override
  String get invalidOtp => 'Nambala yolakwika. Yesaninso.';

  @override
  String get helpLine => 'Mukufuna thandizo? Imbani 0800 123 456 (mfuli)';

  @override
  String season(String season) {
    return 'Nyengo $season · Nthawi ya Kulima';
  }

  @override
  String hello(String name) {
    return 'Moni, $name';
  }

  @override
  String get quickActions => 'Zochita Msanga';

  @override
  String get myCoupons => 'Makuponi Anga';

  @override
  String get findDealer => 'Pezani Wogulitsa';

  @override
  String get myProfile => 'Mbiri Yanga';

  @override
  String get help => 'Thandizo';

  @override
  String get inputCoupons => 'Makuponi a Zofunikira';

  @override
  String get viewAll => 'Onani zonse →';

  @override
  String get total => 'Zonse';

  @override
  String get pending => 'Zikudikira';

  @override
  String get redeemed => 'Zagwiritsidwa';

  @override
  String get available => 'Zilipo';

  @override
  String get registrationVerified => 'Kulembetsa Kutsimikiziwa';

  @override
  String get registrationPending => 'Kulembetsa Kukudikira';

  @override
  String farmDetails(String size) {
    return 'Kukula kwa munda: $size ha · NID yotsimikiziwa';
  }

  @override
  String get active => 'Wogwira ntchito';

  @override
  String get nearbyDealers => 'Agulitsa Pafupi';

  @override
  String get searchDealers => 'Sakani agulitsa...';

  @override
  String get tapToShowQr => 'Dotani kuwonetsa QR';

  @override
  String get couponWarning =>
      'Kuponi izi zingagwiritsidwe ntchito kamodzi kokha. Musagawane nambala yanu ya QR.';

  @override
  String showThisTo(String dealer) {
    return 'Onetsa QR iyi kwa: $dealer';
  }

  @override
  String get myProfileTitle => 'Mbiri Yanga';

  @override
  String get district => 'Boma';

  @override
  String get village => 'Mudzi';

  @override
  String get phone => 'Foni';

  @override
  String get farmSize => 'Kukula kwa Munda';

  @override
  String hectares(String size) {
    return '$size ma-hectare';
  }

  @override
  String get registrationStatus => 'Mkhalidwe wa Kulembetsa';

  @override
  String get offlineBanner => 'Mulibe intaneti. Mukuwonetsa deta yosungidwa.';

  @override
  String get helpSupport => 'Thandizo';

  @override
  String get helpAvailability => 'Lun–Lol, 7am–5pm';

  @override
  String get language => 'Chilankhulo';

  @override
  String get english => 'Chingerezi';

  @override
  String get chichewa => 'Chichewa';
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ekrili/core/configs/constants/app_localization_constants.dart';

/// L'application est en français (le choix de la langue a été retiré :
/// les écrans de location n'étaient traduits qu'en partie).
final appLocalizationsProvider = Provider<AppLocalizations>((ref) {
  return AppLocalizations(const Locale('fr'));
});

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    AppLocalizationConstants.en: {
      // Authentication
      AppLocalizationConstants.phoneNumber: 'Phone Number',
      AppLocalizationConstants.enterOTP: 'Enter OTP',
      AppLocalizationConstants.verifyOTP: 'Verify OTP',

      // Scooter Related
      AppLocalizationConstants.findNearby: 'Find Nearby Scooters',
      AppLocalizationConstants.scanQR: 'Scan QR Code',
      AppLocalizationConstants.startRide: 'Start Ride',
      AppLocalizationConstants.endRide: 'End Ride',
      AppLocalizationConstants.pauseRide: 'Pause Ride',
      AppLocalizationConstants.resumeRide: 'Resume Ride',

      // Wallet
      AppLocalizationConstants.wallet: 'Wallet',
      AppLocalizationConstants.addMoney: 'Add Money',
      AppLocalizationConstants.transactions: 'Transactions',

      // Profile
      AppLocalizationConstants.profile: 'Profile',
      AppLocalizationConstants.editProfile: 'Edit Profile',
      AppLocalizationConstants.settings: 'Settings',
      AppLocalizationConstants.language: 'Language',

      // Ride Status
      AppLocalizationConstants.searching: 'Searching for Scooters',
      AppLocalizationConstants.rideInProgress: 'Ride in Progress',
      AppLocalizationConstants.timeElapsed: 'Time Elapsed',
      AppLocalizationConstants.distance: 'Distance',
      AppLocalizationConstants.cost: 'Cost',

      //Others
      AppLocalizationConstants.english: 'English',
      AppLocalizationConstants.arabic: 'Arabic',
      AppLocalizationConstants.french: 'French',
      AppLocalizationConstants.guest: 'Guest',
      AppLocalizationConstants.account: 'Account',
      AppLocalizationConstants.logout: 'Logout',
      AppLocalizationConstants.gender: 'Gender',

      //Settings
      AppLocalizationConstants.appearance: 'Appearance',
      AppLocalizationConstants.darkMode: 'Dark Mode',
      AppLocalizationConstants.lightMode: 'Light Mode',
      AppLocalizationConstants.langAndRegion: 'Language and Region',
      AppLocalizationConstants.notifications: 'Notifications',
      AppLocalizationConstants.pushNotifications: 'Push Notifications',
      AppLocalizationConstants.emailNotifications: 'Email Notifications',
      AppLocalizationConstants.about: 'About',
      AppLocalizationConstants.appVersion: 'App Version',
      AppLocalizationConstants.privacyPolicy: 'Privacy Policy',
      AppLocalizationConstants.termsOfService: 'Terms of Service',

      // OTP Screen
      AppLocalizationConstants.otpSentTo: 'OTP sent to',
      AppLocalizationConstants.resendIn: 'Resend in',
      AppLocalizationConstants.seconds: 'seconds',
      AppLocalizationConstants.resendOtp: 'Resend OTP',
      AppLocalizationConstants.verifyOtp: 'Verify OTP',
      AppLocalizationConstants.paymentMethods: 'Payment Methods',
      AppLocalizationConstants.seeAll: 'See All',
      AppLocalizationConstants.addNewPaymentMethod: 'Add New Payment Method',

      // Drawer
      AppLocalizationConstants.helpAndSupport: 'Help & Support',

      // Ride Related
      AppLocalizationConstants.rideEnded: 'Ride Ended',
      AppLocalizationConstants.rideEndedSuccessfully:
          'Your ride has been ended successfully.',
      AppLocalizationConstants.failedToEndRide: 'Failed to end ride',
      AppLocalizationConstants.batteryLevel: 'Battery Level',
      AppLocalizationConstants.lastStation: 'Last Station',
      AppLocalizationConstants.scooterStatus: 'Status',
      AppLocalizationConstants.ok: 'OK',
      AppLocalizationConstants.error: 'Error',
    },
    AppLocalizationConstants.fr: {
      AppLocalizationConstants.phoneNumber: 'Numéro de téléphone',
      AppLocalizationConstants.enterOTP: 'Saisissez le code',
      AppLocalizationConstants.verifyOTP: 'Vérifier le code',
      AppLocalizationConstants.findNearby: 'Véhicules à proximité',
      AppLocalizationConstants.scanQR: 'Scanner le QR code',
      AppLocalizationConstants.startRide: 'Démarrer la location',
      AppLocalizationConstants.endRide: 'Terminer la location',
      AppLocalizationConstants.pauseRide: 'Mettre en pause',
      AppLocalizationConstants.resumeRide: 'Reprendre',
      AppLocalizationConstants.wallet: 'Portefeuille',
      AppLocalizationConstants.addMoney: "Ajouter de l'argent",
      AppLocalizationConstants.transactions: 'Transactions',
      AppLocalizationConstants.profile: 'Profil',
      AppLocalizationConstants.editProfile: 'Modifier le profil',
      AppLocalizationConstants.settings: 'Paramètres',
      AppLocalizationConstants.language: 'Langue',
      AppLocalizationConstants.searching: 'Recherche de véhicules',
      AppLocalizationConstants.rideInProgress: 'Location en cours',
      AppLocalizationConstants.timeElapsed: 'Temps écoulé',
      AppLocalizationConstants.distance: 'Distance',
      AppLocalizationConstants.cost: 'Coût',
      AppLocalizationConstants.english: 'Anglais',
      AppLocalizationConstants.arabic: 'Arabe',
      AppLocalizationConstants.guest: 'Invité',
      AppLocalizationConstants.account: 'Compte',
      AppLocalizationConstants.logout: 'Se déconnecter',
      AppLocalizationConstants.gender: 'Genre',
      AppLocalizationConstants.appearance: 'Apparence',
      AppLocalizationConstants.darkMode: 'Mode sombre',
      AppLocalizationConstants.lightMode: 'Mode clair',
      AppLocalizationConstants.langAndRegion: 'Langue et région',
      AppLocalizationConstants.notifications: 'Notifications',
      AppLocalizationConstants.pushNotifications: 'Notifications push',
      AppLocalizationConstants.emailNotifications: 'Notifications par email',
      AppLocalizationConstants.about: 'À propos',
      AppLocalizationConstants.appVersion: "Version de l'application",
      AppLocalizationConstants.privacyPolicy: 'Politique de confidentialité',
      AppLocalizationConstants.termsOfService: "Conditions d'utilisation",
      AppLocalizationConstants.otpSentTo: 'Code envoyé au',
      AppLocalizationConstants.resendIn: 'Renvoyer dans',
      AppLocalizationConstants.seconds: 'secondes',
      AppLocalizationConstants.resendOtp: 'Renvoyer le code',
      AppLocalizationConstants.verifyOtp: 'Vérifier le code',
      AppLocalizationConstants.paymentMethods: 'Moyens de paiement',
      AppLocalizationConstants.seeAll: 'Tout voir',
      AppLocalizationConstants.addNewPaymentMethod: 'Ajouter un moyen de paiement',
      AppLocalizationConstants.helpAndSupport: 'Aide et assistance',
      AppLocalizationConstants.rideEnded: 'Location terminée',
      AppLocalizationConstants.rideEndedSuccessfully: 'Votre location est bien terminée.',
      AppLocalizationConstants.failedToEndRide: 'Impossible de terminer la location',
      AppLocalizationConstants.batteryLevel: 'Niveau de batterie',
      AppLocalizationConstants.lastStation: 'Dernière position',
      AppLocalizationConstants.scooterStatus: 'État',
      AppLocalizationConstants.ok: 'OK',
      AppLocalizationConstants.error: 'Erreur',
      AppLocalizationConstants.french: 'Français',
    },
    AppLocalizationConstants.ar: {
      // Authentication
      AppLocalizationConstants.phoneNumber: 'رقم الهاتف',
      AppLocalizationConstants.enterOTP: 'أدخل رمز التحقق',
      AppLocalizationConstants.verifyOTP: 'تحقق من الرمز',

      // Scooter Related
      AppLocalizationConstants.findNearby: 'ابحث عن سكوتر قريب',
      AppLocalizationConstants.scanQR: 'مسح رمز QR',
      AppLocalizationConstants.startRide: 'ابدأ الرحلة',
      AppLocalizationConstants.endRide: 'إنهاء الرحلة',
      AppLocalizationConstants.pauseRide: 'إيقاف مؤقت',
      AppLocalizationConstants.resumeRide: 'استئناف الرحلة',

      // Wallet
      AppLocalizationConstants.wallet: 'المحفظة',
      AppLocalizationConstants.addMoney: 'إضافة رصيد',
      AppLocalizationConstants.transactions: 'المعاملات',

      // Profile
      AppLocalizationConstants.profile: 'الملف الشخصي',
      AppLocalizationConstants.editProfile: 'تعديل الملف',
      AppLocalizationConstants.settings: 'الإعدادات',
      AppLocalizationConstants.language: 'اللغة',

      // Ride Status
      AppLocalizationConstants.searching: 'البحث عن سكوتر',
      AppLocalizationConstants.rideInProgress: 'رحلة جارية',
      AppLocalizationConstants.timeElapsed: 'الوقت المنقضي',
      AppLocalizationConstants.distance: 'المسافة',
      AppLocalizationConstants.cost: 'التكلفة',

      //Others
      AppLocalizationConstants.english: 'الإنجليزية',
      AppLocalizationConstants.arabic: 'العربية',
      AppLocalizationConstants.french: 'الفرنسية',
      AppLocalizationConstants.guest: 'زائر',
      AppLocalizationConstants.account: 'الحساب',
      AppLocalizationConstants.logout: 'تسجيل الخروج',
      AppLocalizationConstants.gender: 'الجنس',

      //Settings
      AppLocalizationConstants.appearance: 'المظهر',
      AppLocalizationConstants.darkMode: 'الوضع الداكن',
      AppLocalizationConstants.lightMode: 'الوضع الفاتح',
      AppLocalizationConstants.langAndRegion: 'اللغة والمنطقة',
      AppLocalizationConstants.notifications: 'الإشعارات',
      AppLocalizationConstants.pushNotifications: 'إشعارات الدفع',
      AppLocalizationConstants.emailNotifications: 'إشعارات البريد الإلكتروني',
      AppLocalizationConstants.about: 'حول',
      AppLocalizationConstants.appVersion: 'إصدار التطبيق',
      AppLocalizationConstants.privacyPolicy: 'سياسة الخصوصية',
      AppLocalizationConstants.termsOfService: 'شروط الخدمة',

      // OTP Sreen
      AppLocalizationConstants.otpSentTo: 'تم إرسال رمز التحقق إلى',
      AppLocalizationConstants.resendOtp: 'إعادة إرسال رمز التحقق',
      AppLocalizationConstants.verifyOtp: 'تحقق من الرمز',
      AppLocalizationConstants.seconds: 'ثواني',
      AppLocalizationConstants.resendIn: 'إعادة إرسال في',
      AppLocalizationConstants.paymentMethods: 'طرق الدفع',
      AppLocalizationConstants.seeAll: 'عرض الكل',
      AppLocalizationConstants.addNewPaymentMethod: 'إضافة طريقة دفع جديدة',

      // Drawer
      AppLocalizationConstants.helpAndSupport: 'المساعدة والدعم',

      // Ride Related
      AppLocalizationConstants.rideEnded: 'انتهت الرحلة',
      AppLocalizationConstants.rideEndedSuccessfully: 'تم إنهاء رحلتك بنجاح',
      AppLocalizationConstants.failedToEndRide: 'فشل في إنهاء الرحلة',
      AppLocalizationConstants.batteryLevel: 'مستوى البطارية',
      AppLocalizationConstants.lastStation: 'المحطة الأخيرة',
      AppLocalizationConstants.scooterStatus: 'الحالة',
      AppLocalizationConstants.ok: 'موافق',
      AppLocalizationConstants.error: 'خطأ',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['fr', 'en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

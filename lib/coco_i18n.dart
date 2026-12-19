import 'package:flutter/widgets.dart';

class CocoI18n {
  final bool isAr;
  const CocoI18n(this.isAr);

  static CocoI18n of(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode.toLowerCase();
    return CocoI18n(code == 'ar');
  }

  TextDirection get direction => isAr ? TextDirection.rtl : TextDirection.ltr;

  String get appName => 'COCO';
  String get copyright => '© 2026 COCO. All rights reserved.';

  String get login => isAr ? 'تسجيل الدخول' : 'Sign In';
  String get register => isAr ? 'إنشاء حساب' : 'Sign Up';
  String get emailTab => isAr ? 'البريد الإلكتروني' : 'Email';
  String get phoneTab => isAr ? 'رقم الهاتف' : 'Phone';

  String get emailHint => isAr ? 'البريد الإلكتروني' : 'Email address';
  String get phoneHint => isAr ? 'رقم الهاتف (مثال: +9647...)' : 'Phone (e.g. +9647...)';
  String get passwordHint => isAr ? 'كلمة المرور' : 'Password';
  String get confirmPasswordHint => isAr ? 'تأكيد كلمة المرور' : 'Confirm password';

  String get forgotPassword => isAr ? 'نسيت كلمة المرور؟' : 'Forgot password?';
  String get switchToRegister => isAr ? 'مستخدم جديد؟ أنشئ حساباً' : 'New here? Create an account';
  String get switchToLogin => isAr ? 'لديك حساب؟ سجّل الدخول' : 'Have an account? Sign in';

  String get otpTitle => isAr ? 'رمز التحقق (6 أرقام)' : '6-Digit Verification Code';
  String get otpHint => isAr ? 'أدخل الرمز المكوّن من 6 أرقام' : 'Enter 6-digit OTP';
  String get verifyBtn => isAr ? 'تحقق الآن' : 'Verify';
  String get resendBtn => isAr ? 'إعادة إرسال الرمز' : 'Resend code';
  String resendIn(int sec) => isAr ? 'إعادة الإرسال خلال $sec ثانية' : 'Resend in ${sec}s';

  String get resetTitle => isAr ? 'استعادة كلمة المرور' : 'Password Recovery';
  String get sendCodeBtn => isAr ? 'إرسال رمز الاستعادة' : 'Send recovery code';
  String get newPasswordTitle => isAr ? 'تعيين كلمة مرور جديدة' : 'Set New Password';
  String get savePasswordBtn => isAr ? 'حفظ كلمة المرور' : 'Save password';

  String get homeTitle => isAr ? 'الصفحة الرئيسية - COCO' : 'COCO Home';
  String get logoutBtn => isAr ? 'تسجيل الخروج' : 'Sign Out';

  String get errRequired => isAr ? 'هذا الحقل مطلوب.' : 'This field is required.';
  String get errEmail => isAr ? 'أدخل بريداً إلكترونياً صحيحاً.' : 'Enter a valid email.';
  String get errPhone => isAr ? 'أدخل رقماً دولياً صحيحاً يبدأ بـ +.' : 'Enter a valid phone starting with +.';
  String get errPassShort => isAr ? 'كلمة المرور 8 أحرف على الأقل.' : 'Password must be at least 8 chars.';
  String get errPassLong => isAr ? 'كلمة المرور طويلة جداً.' : 'Password is too long.';
  String get errPassMismatch => isAr ? 'كلمتا المرور غير متطابقتين.' : 'Passwords do not match.';
  String get errOtp => isAr ? 'أدخل رمزاً من 6 أرقام.' : 'Enter a 6-digit code.';
  String get errSessionInvalid => isAr
      ? 'الجلسة غير صالحة أو منتهية. أعد طلب رمز الاستعادة.'
      : 'Session is invalid or expired. Request a new recovery code.';
}

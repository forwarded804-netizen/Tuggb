import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'coco_i18n.dart';

enum AuthChannel { email, phone }

class CocoAuthResult {
  final bool ok;
  final String? message;
  final bool requiresOtp;
  final OtpType? otpType;

  const CocoAuthResult({
    required this.ok,
    this.message,
    this.requiresOtp = false,
    this.otpType,
  });
}

class CocoAuthService {
  SupabaseClient get _client => Supabase.instance.client;

  Session? get session => _client.auth.currentSession;
  User? get user => _client.auth.currentUser;

  bool get hasValidSession {
    final current = session;
    if (current == null || current.accessToken.isEmpty) return false;
    final expiresAt = current.expiresAt;
    if (expiresAt == null) return false;
    final nowSeconds = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    return expiresAt > nowSeconds + 15;
  }

  String cleanEmail(String raw) => raw.trim().toLowerCase();
  String cleanPhone(String raw) => raw.trim().replaceAll(RegExp(r'\s+'), '');

  String _mapError(Object error, {required bool isAr, bool unifiedAuth = false}) {
    if (error is TimeoutException || error.toString().toLowerCase().contains('socket')) {
      return isAr
          ? 'تعذّر الاتصال بالإنترنت. حاول مجدداً.'
          : 'Network error. Please try again.';
    }
    if (error is AuthException) {
      if (unifiedAuth) {
        return isAr ? 'بيانات الدخول غير صحيحة.' : 'Invalid credentials.';
      }
      final message = error.message.toLowerCase();
      if (message.contains('expired') ||
          message.contains('invalid') ||
          message.contains('otp') ||
          message.contains('token')) {
        return isAr
            ? 'الرمز غير صحيح أو منتهي الصلاحية.'
            : 'Invalid or expired code.';
      }
      return isAr
          ? 'تعذّر إتمام العملية. تحقق من البيانات وإعدادات الخدمة.'
          : 'Unable to complete the request. Check your details and service settings.';
    }
    return isAr ? 'حدث خطأ غير متوقع.' : 'An unexpected error occurred.';
  }

  Future<CocoAuthResult> signUp({
    required AuthChannel channel,
    required String target,
    required String password,
    required bool isAr,
  }) async {
    try {
      final AuthResponse response;
      if (channel == AuthChannel.email) {
        response = await _client.auth.signUp(
          email: cleanEmail(target),
          password: password,
        );
      } else {
        response = await _client.auth.signUp(
          phone: cleanPhone(target),
          password: password,
        );
      }

      final needsOtp = response.session == null;
      return CocoAuthResult(
        ok: true,
        requiresOtp: needsOtp,
        otpType: channel == AuthChannel.email ? OtpType.signup : OtpType.sms,
        message: needsOtp
            ? (isAr
                ? 'تم إرسال رمز التحقق.'
                : 'A verification code has been sent.')
            : null,
      );
    } catch (error) {
      return CocoAuthResult(ok: false, message: _mapError(error, isAr: isAr));
    }
  }

  Future<CocoAuthResult> signIn({
    required AuthChannel channel,
    required String target,
    required String password,
    required bool isAr,
  }) async {
    try {
      if (channel == AuthChannel.email) {
        await _client.auth.signInWithPassword(
          email: cleanEmail(target),
          password: password,
        );
      } else {
        await _client.auth.signInWithPassword(
          phone: cleanPhone(target),
          password: password,
        );
      }
      return const CocoAuthResult(ok: true);
    } catch (error) {
      return CocoAuthResult(
        ok: false,
        message: _mapError(error, isAr: isAr, unifiedAuth: true),
      );
    }
  }

  Future<CocoAuthResult> verifyOtp({
    required AuthChannel channel,
    required String target,
    required String token,
    required OtpType type,
    required bool isAr,
  }) async {
    try {
      final cleanToken = token.trim();
      if (!RegExp(r'^\d{6}$').hasMatch(cleanToken)) {
        return CocoAuthResult(
          ok: false,
          message: isAr ? 'أدخل رمزاً صحيحاً من 6 أرقام.' : 'Enter a valid 6-digit code.',
        );
      }

      final AuthResponse response;
      if (channel == AuthChannel.email) {
        response = await _client.auth.verifyOTP(
          email: cleanEmail(target),
          token: cleanToken,
          type: type,
        );
      } else {
        response = await _client.auth.verifyOTP(
          phone: cleanPhone(target),
          token: cleanToken,
          type: type,
        );
      }

      // Do not accept an unrelated session that existed before OTP verification.
      if (response.session == null) {
        return CocoAuthResult(
          ok: false,
          message: isAr
              ? 'لم يتم إنشاء جلسة بعد التحقق. أعد طلب الرمز.'
              : 'Verification did not create a session. Request a new code.',
        );
      }
      return const CocoAuthResult(ok: true);
    } catch (error) {
      return CocoAuthResult(ok: false, message: _mapError(error, isAr: isAr));
    }
  }

  Future<CocoAuthResult> resendOtp({
    required AuthChannel channel,
    required String target,
    required OtpType type,
    required bool isAr,
  }) async {
    try {
      if (type == OtpType.recovery && channel == AuthChannel.email) {
        await _client.auth.resetPasswordForEmail(cleanEmail(target));
      } else if (type == OtpType.recovery && channel == AuthChannel.phone) {
        await _client.auth.signInWithOtp(
          phone: cleanPhone(target),
          shouldCreateUser: false,
        );
      } else if (channel == AuthChannel.email) {
        await _client.auth.resend(type: type, email: cleanEmail(target));
      } else {
        await _client.auth.resend(type: type, phone: cleanPhone(target));
      }
      return CocoAuthResult(
        ok: true,
        message: isAr ? 'تمت إعادة إرسال الرمز.' : 'The code has been resent.',
      );
    } catch (error) {
      return CocoAuthResult(ok: false, message: _mapError(error, isAr: isAr));
    }
  }

  Future<CocoAuthResult> sendRecoveryCode({
    required AuthChannel channel,
    required String target,
    required bool isAr,
  }) async {
    try {
      if (channel == AuthChannel.email) {
        // Supabase must have an email template configured to display {{ .Token }}.
        await _client.auth.resetPasswordForEmail(cleanEmail(target));
      } else {
        // Phone recovery is performed by authenticating the existing phone account
        // with an SMS OTP, then allowing the authenticated user to change the password.
        await _client.auth.signInWithOtp(
          phone: cleanPhone(target),
          shouldCreateUser: false,
        );
      }
      return CocoAuthResult(
        ok: true,
        message: isAr
            ? 'إذا كان الحساب مسجلاً فسيصلك رمز التحقق.'
            : 'If the account exists, a verification code will be sent.',
      );
    } catch (error) {
      return CocoAuthResult(ok: false, message: _mapError(error, isAr: isAr));
    }
  }

  Future<CocoAuthResult> updatePassword({
    required String newPassword,
    required bool isAr,
  }) async {
    if (!hasValidSession) {
      return CocoAuthResult(
        ok: false,
        message: CocoI18n(isAr).errSessionInvalid,
      );
    }

    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
      return CocoAuthResult(
        ok: true,
        message: isAr ? 'تم تحديث كلمة المرور بنجاح.' : 'Password updated successfully.',
      );
    } catch (error) {
      return CocoAuthResult(ok: false, message: _mapError(error, isAr: isAr));
    }
  }

  Future<void> signOut() => _client.auth.signOut();
}

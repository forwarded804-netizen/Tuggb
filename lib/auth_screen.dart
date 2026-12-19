import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'coco_auth_service.dart';
import 'coco_home_screen.dart';
import 'coco_i18n.dart';
import 'otp_verification_screen.dart';
import 'recovery_screens.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _auth = CocoAuthService();
  final _formKey = GlobalKey<FormState>();
  final _targetCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _isRegister = false;
  AuthChannel _channel = AuthChannel.email;
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _targetCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isAr = CocoI18n.of(context).isAr;
    setState(() {
      _loading = true;
      _error = null;
    });

    final res = _isRegister
        ? await _auth.signUp(
            channel: _channel,
            target: _targetCtrl.text,
            password: _passCtrl.text,
            isAr: isAr,
          )
        : await _auth.signIn(
            channel: _channel,
            target: _targetCtrl.text,
            password: _passCtrl.text,
            isAr: isAr,
          );

    if (!mounted) return;
    setState(() => _loading = false);

    if (!res.ok) {
      setState(() => _error = res.message);
      return;
    }

    if (res.requiresOtp) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => OtpVerificationScreen(
            channel: _channel,
            target: _targetCtrl.text,
            otpType: res.otpType ??
                (_channel == AuthChannel.email ? OtpType.signup : OtpType.sms),
            nextIsRecovery: false,
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CocoHomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i18n = CocoI18n.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      const Icon(Icons.hexagon_outlined, size: 48, color: Colors.black),
                      const SizedBox(height: 8),
                      Text(
                        _isRegister ? i18n.register : i18n.login,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SegmentedButton<AuthChannel>(
                        segments: [
                          ButtonSegment(value: AuthChannel.email, label: Text(i18n.emailTab)),
                          ButtonSegment(value: AuthChannel.phone, label: Text(i18n.phoneTab)),
                        ],
                        selected: {_channel},
                        onSelectionChanged: _loading
                            ? null
                            : (s) => setState(() {
                                  _channel = s.first;
                                  _error = null;
                                }),
                      ),
                      const SizedBox(height: 18),
                      if (_error != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.red, width: 1.4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(_error!, style: const TextStyle(color: Colors.red)),
                        ),
                        const SizedBox(height: 14),
                      ],
                      TextFormField(
                        controller: _targetCtrl,
                        style: const TextStyle(color: Colors.black),
                        keyboardType: _channel == AuthChannel.email
                            ? TextInputType.emailAddress
                            : TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: _channel == AuthChannel.email ? i18n.emailHint : i18n.phoneHint,
                        ),
                        validator: (v) {
                          final t = (v ?? '').trim();
                          if (t.isEmpty) return i18n.errRequired;
                          if (_channel == AuthChannel.email && (!t.contains('@') || !t.contains('.'))) {
                            return i18n.errEmail;
                          }
                          if (_channel == AuthChannel.phone && !t.startsWith('+')) {
                            return i18n.errPhone;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        style: const TextStyle(color: Colors.black),
                        decoration: InputDecoration(
                          labelText: i18n.passwordHint,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure ? Icons.visibility_off : Icons.visibility,
                              color: Colors.black,
                            ),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) {
                          final p = v ?? '';
                          if (p.length < 8) return i18n.errPassShort;
                          if (p.length > 128) return i18n.errPassLong;
                          return null;
                        },
                      ),
                      if (_isRegister) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirmCtrl,
                          obscureText: _obscure,
                          style: const TextStyle(color: Colors.black),
                          decoration: InputDecoration(labelText: i18n.confirmPasswordHint),
                          validator: (v) {
                            if (v != _passCtrl.text) return i18n.errPassMismatch;
                            return null;
                          },
                        ),
                      ],
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: _loading
                              ? null
                              : () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ForgotPasswordScreen(initialChannel: _channel),
                                    ),
                                  ),
                          child: Text(i18n.forgotPassword, style: const TextStyle(color: Colors.black)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _loading ? null : _submit,
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                                )
                              : Text(_isRegister ? i18n.register : i18n.login),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _loading
                            ? null
                            : () => setState(() {
                                  _isRegister = !_isRegister;
                                  _error = null;
                                }),
                        child: Text(
                          _isRegister ? i18n.switchToLogin : i18n.switchToRegister,
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(i18n.copyright, style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ),
          ],
        ),
      ),
    );
  }
}

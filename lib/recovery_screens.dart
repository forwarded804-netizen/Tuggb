import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'coco_auth_service.dart';
import 'coco_i18n.dart';
import 'otp_verification_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final AuthChannel initialChannel;
  const ForgotPasswordScreen({super.key, required this.initialChannel});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _auth = CocoAuthService();
  final _formKey = GlobalKey<FormState>();
  final _ctrl = TextEditingController();
  late AuthChannel _channel = widget.initialChannel;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final i18n = CocoI18n.of(context);
    final raw = _ctrl.text.trim();

    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await _auth.sendRecoveryCode(
      channel: _channel,
      target: raw,
      isAr: i18n.isAr,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (!res.ok) {
      setState(() => _error = res.message);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpVerificationScreen(
          channel: _channel,
          target: raw,
          otpType: _channel == AuthChannel.email ? OtpType.recovery : OtpType.sms,
          nextIsRecovery: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i18n = CocoI18n.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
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
                      Text(
                        i18n.resetTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),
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
                      const SizedBox(height: 16),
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
                        controller: _ctrl,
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
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _loading ? null : _send,
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                                )
                              : Text(i18n.sendCodeBtn),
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

class SetNewPasswordScreen extends StatefulWidget {
  const SetNewPasswordScreen({super.key});

  @override
  State<SetNewPasswordScreen> createState() => _SetNewPasswordScreenState();
}

class _SetNewPasswordScreenState extends State<SetNewPasswordScreen> {
  final _auth = CocoAuthService();
  final _formKey = GlobalKey<FormState>();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final i18n = CocoI18n.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });

    final res = await _auth.updatePassword(
      newPassword: _passCtrl.text,
      isAr: i18n.isAr,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (!res.ok) {
      setState(() => _error = res.message);
      return;
    }

    // Password recovery must finish at the login screen, not enter the app.
    // AuthScreen is the root route that opened the recovery flow.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final i18n = CocoI18n.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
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
                      Text(
                        i18n.newPasswordTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 16),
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
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _loading ? null : _save,
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                                )
                              : Text(i18n.savePasswordBtn),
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

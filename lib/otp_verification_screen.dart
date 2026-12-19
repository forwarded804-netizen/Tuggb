import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'coco_auth_service.dart';
import 'coco_home_screen.dart';
import 'coco_i18n.dart';
import 'recovery_screens.dart';

class OtpVerificationScreen extends StatefulWidget {
  final AuthChannel channel;
  final String target;
  final OtpType otpType;
  final bool nextIsRecovery;

  const OtpVerificationScreen({
    super.key,
    required this.channel,
    required this.target,
    required this.otpType,
    required this.nextIsRecovery,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _auth = CocoAuthService();
  final _otpCtrl = TextEditingController();
  Timer? _countdown;
  int _secondsLeft = 60;
  bool _loading = false;
  String? _message;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdown?.cancel();
    setState(() => _secondsLeft = 60);
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _countdown?.cancel();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_loading) return;
    final i18n = CocoI18n.of(context);
    final code = _otpCtrl.text.trim();
    if (code.length != 6) {
      setState(() {
        _message = i18n.errOtp;
        _isError = true;
      });
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    final res = await _auth.verifyOtp(
      channel: widget.channel,
      target: widget.target,
      token: code,
      type: widget.otpType,
      isAr: i18n.isAr,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (!res.ok) {
      setState(() {
        _message = res.message;
        _isError = true;
      });
      return;
    }

    if (widget.nextIsRecovery && !_auth.hasValidSession) {
      setState(() {
        _message = i18n.errSessionInvalid;
        _isError = true;
      });
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => widget.nextIsRecovery
            ? const SetNewPasswordScreen()
            : const CocoHomeScreen(),
      ),
      (_) => false,
    );
  }

  Future<void> _resend() async {
    if (_loading || _secondsLeft > 0) return;
    final isAr = CocoI18n.of(context).isAr;
    setState(() => _loading = true);

    final res = await _auth.resendOtp(
      channel: widget.channel,
      target: widget.target,
      type: widget.otpType,
      isAr: isAr,
    );

    if (!mounted) return;
    setState(() {
      _loading = false;
      _message = res.message;
      _isError = !res.ok;
    });
    if (res.ok) _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final i18n = CocoI18n.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(i18n.otpTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)),
            const SizedBox(height: 8),
            Text(widget.target, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 18),
            if (_message != null) ...[
              Text(_message!, style: TextStyle(color: _isError ? Colors.red : Colors.black)),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _otpCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(color: Colors.black, fontSize: 22, letterSpacing: 8),
              decoration: InputDecoration(hintText: i18n.otpHint, counterText: ''),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                onPressed: _loading ? null : _verify,
                child: Text(i18n.verifyBtn),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: (_loading || _secondsLeft > 0) ? null : _resend,
              child: Text(
                _secondsLeft > 0 ? i18n.resendIn(_secondsLeft) : i18n.resendBtn,
                style: const TextStyle(color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

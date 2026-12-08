import 'dart:async';

import 'package:material_ui/material_ui.dart';
// If you get an error on the line above, use this one instead:
// import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../main.dart' show MainNavigation;
import '../data/account_service.dart';
import '../data/vrienden_repository.dart';

const Color _pink = Color(0xFFFF2E93);
const Color _lilac = Color(0xFFCFC6F5);

/// Page where the user fills in the code from the verification email.
class VerifyCodePage extends StatefulWidget {
  const VerifyCodePage({
    super.key,
    required this.email,
    required this.vriendenRepository,
    this.account,
  });

  final String email;
  final VriendenRepository vriendenRepository;
  final AccountService? account;

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  final TextEditingController _codeController = TextEditingController();
  bool _busy = false;

  // "Send again" is blocked for 60 seconds so nobody spams the email
  int _cooldown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_cooldown <= 1) {
        t.cancel();
      }
      setState(() => _cooldown--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _verify() async {
    final code = _codeController.text.trim();
    if (code.length < 6) {
      _message('Fill in the code from your email');
      return;
    }
    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.verifyOTP(
        type: OtpType.signup,
        email: widget.email,
        token: code,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainNavigation(
            vriendenRepository: widget.vriendenRepository,
            account: widget.account,
          ),
        ),
        (route) => false,
      );
    } on AuthException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('Something went wrong. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    try {
      await Supabase.instance.client.auth
          .resend(type: OtpType.signup, email: widget.email);
      _message('We sent a new code to ${widget.email}');
      _startCooldown();
    } on AuthException catch (e) {
      _message(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _cooldown <= 0;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4A4078), Color(0xFF120B2E), Color(0xFF120B2E)],
            stops: [0.0, 0.38, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back_ios_new,
                                  size: 18, color: _lilac),
                              SizedBox(width: 10),
                              Text('Back',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontFamily: 'Georgia',
                                    fontFamilyFallback: ['serif'],
                                  )),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 80),
                    const Icon(Icons.mark_email_read_outlined,
                        color: _pink, size: 56),
                    const SizedBox(height: 20),
                    const Text(
                      'Check your email',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'We sent a 6-digit code to\n${widget.email}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _lilac,
                        fontSize: 14,
                        height: 1.4,
                        fontFamily: 'Georgia',
                        fontFamilyFallback: ['serif'],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ---------- Code field ----------
                    Container(
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFF8E8E8E), width: 2),
                      ),
                      child: TextField(
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 6,
                        style: const TextStyle(
                          color: Color(0xFF120830),
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 10,
                        ),
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: '------',
                          hintStyle: TextStyle(
                            color: Color(0xFF9A9A9A),
                            letterSpacing: 10,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 18),
                        ),
                        onSubmitted: (_) => _verify(),
                      ),
                    ),
                    const SizedBox(height: 28),

                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _busy ? null : _verify,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _pink,
                          foregroundColor: const Color(0xFF1A0B3B),
                          disabledBackgroundColor: const Color(0x99FF2E93),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: _busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Color(0xFF1A0B3B),
                                ),
                              )
                            : const Text(
                                'Verify',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Didn't get an email ?  ",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontFamily: 'Georgia',
                              fontFamilyFallback: ['serif'],
                            )),
                        GestureDetector(
                          onTap: canResend ? _resend : null,
                          child: Text(
                            canResend ? 'Send again' : 'Send again ($_cooldown)',
                            style: TextStyle(
                              color: canResend ? _pink : Colors.white38,
                              fontSize: 13,
                              fontFamily: 'Georgia',
                              fontFamilyFallback: const ['serif'],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Also check your spam folder.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

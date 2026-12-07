import 'package:material_ui/material_ui.dart';
// If you get an error on the line above, use this one instead:
// import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../main.dart' show MainNavigation;
import '../data/account_service.dart';
import '../data/vrienden_repository.dart';
import 'signup_page.dart';

const Color _pink = Color(0xFFFF2E93);
const Color _lilac = Color(0xFFCFC6F5);

const TextStyle _serif13 = TextStyle(
  color: Colors.white,
  fontSize: 13,
  fontFamily: 'Georgia',
  fontFamilyFallback: ['serif'],
);

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.vriendenRepository,
    this.account,
  });

  final VriendenRepository vriendenRepository;
  final AccountService? account; // null in demo mode

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _busy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _goToApp() {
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
  }

  Future<void> _onLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _message('Please fill in your email and password');
      return;
    }

    // Demo mode (no Supabase set up): just go into the app
    if (widget.account == null) {
      _goToApp();
      return;
    }

    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth
          .signInWithPassword(email: email, password: password);
      _goToApp();
    } on AuthException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('Something went wrong. Check your internet and try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _message('Fill in your email first, then tap "Forgot password"');
      return;
    }
    if (widget.account == null) {
      _message('Demo mode: no email can be sent');
      return;
    }
    try {
      // On the web the link in the email brings you back to this same address
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? Uri.base.origin : null,
      );
      _message('We sent a reset link to $email');
    } on AuthException catch (e) {
      _message(e.message);
    }
  }

  Future<void> _onGoogle() async {
    if (widget.account == null) {
      _message('Demo mode: Google login needs Supabase');
      return;
    }
    try {
      // Opens the Google login page. After login you come back to the app.
      await Supabase.instance.client.auth
          .signInWithOAuth(OAuthProvider.google);
    } on AuthException catch (e) {
      _message(e.message);
    } catch (_) {
      _message('Something went wrong. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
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

                    // ---------- Back ----------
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

                    const SizedBox(height: 8),
                    _buildPhotos(),
                    const SizedBox(height: 26),

                    // ---------- Title ----------
                    const Text(
                      'Welcome Back',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Log in to see tonight's lineup",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _lilac,
                        fontSize: 14,
                        fontFamily: 'Georgia',
                        fontFamilyFallback: ['serif'],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ---------- Fields ----------
                    _field(
                      controller: _emailController,
                      hint: 'Enter email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    _field(
                      controller: _passwordController,
                      hint: 'Password',
                      obscure: true,
                    ),
                    const SizedBox(height: 12),

                    // ---------- Remember me / Forgot password ----------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (v) =>
                                    setState(() => _rememberMe = v ?? false),
                                activeColor: _pink,
                                checkColor: Colors.white,
                                side: const BorderSide(
                                    color: Colors.white, width: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text('Remember me', style: _serif13),
                          ],
                        ),
                        GestureDetector(
                          onTap: _onForgotPassword,
                          child: const Text('Forgot password ?',
                              style: _serif13),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // ---------- Log in button ----------
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _busy ? null : _onLogin,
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
                                'Log in',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ---------- Sign in with ----------
                    const Row(
                      children: [
                        Expanded(
                            child: Divider(color: Colors.white38, thickness: 1)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text('Sign in with', style: _serif13),
                        ),
                        Expanded(
                            child: Divider(color: Colors.white38, thickness: 1)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _socialButton('Google', _onGoogle),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _socialButton('Apple', () {
                            // TODO: Apple sign in
                            _message('Apple login is not ready yet');
                          }),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // ---------- Sign up link ----------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account ?  ",
                            style: _serif13),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SignUpPage(
                                  vriendenRepository: widget.vriendenRepository,
                                  account: widget.account,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Sign up',
                            style: TextStyle(
                              color: _pink,
                              fontSize: 13,
                              fontFamily: 'Georgia',
                              fontFamilyFallback: ['serif'],
                            ),
                          ),
                        ),
                      ],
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

  // ---------- Three oval artist photos at the top ----------
  Widget _buildPhotos() {
    return SizedBox(
      height: 170,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 18,
            top: 28,
            child: Transform.rotate(
              angle: -0.10,
              child: _oval('assets/images/neon_nomads.jpg', 96, 132, false),
            ),
          ),
          Positioned(
            right: 18,
            top: 28,
            child: Transform.rotate(
              angle: 0.10,
              child: _oval('assets/images/dj_starlight.jpg', 96, 132, false),
            ),
          ),
          Positioned(
            top: 0,
            child: _oval('assets/images/cosmic_grooves.jpg', 120, 166, true),
          ),
        ],
      ),
    );
  }

  Widget _oval(String path, double w, double h, bool highlight) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w / 2),
        border: Border.all(
          color: highlight ? _pink : const Color(0x2EFFFFFF),
          width: 3,
        ),
        boxShadow: highlight
            ? const [BoxShadow(color: Color(0x73FF2E93), blurRadius: 36)]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(w / 2),
        child: Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFF2A2252),
            child: const Icon(Icons.music_note, color: Colors.white54),
          ),
        ),
      ),
    );
  }

  // ---------- White text field ----------
  Widget _field({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    TextInputType? keyboardType,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF8E8E8E), width: 2),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(color: Color(0xFF120830), fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF6B6B6B),
            fontSize: 15,
            fontFamily: 'Georgia',
            fontFamilyFallback: ['serif'],
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
        ),
      ),
    );
  }

  Widget _socialButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0x8CFFFFFF), width: 1.5),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontFamily: 'Georgia',
            fontFamilyFallback: ['serif'],
          ),
        ),
      ),
    );
  }
}
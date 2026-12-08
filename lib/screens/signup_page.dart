import 'package:material_ui/material_ui.dart';
// If you get an error on the line above, use this one instead:
// import 'package:flutter/material.dart';

import '../main.dart' show MainNavigation;
import '../data/account_service.dart';
import '../data/vrienden_repository.dart';
import 'login_page.dart';

// Serif text styles used in the design
const TextStyle _serif13 = TextStyle(
  color: Colors.white,
  fontSize: 13,
  fontFamily: 'Georgia',
  fontFamilyFallback: ['serif'],
);
const TextStyle _serif16 = TextStyle(
  color: Colors.white,
  fontSize: 16,
  fontFamily: 'Georgia',
  fontFamilyFallback: ['serif'],
);

class SignUpPage extends StatefulWidget {
  const SignUpPage({
    super.key,
    required this.vriendenRepository,
    this.account,
  });

  final VriendenRepository vriendenRepository;
  final AccountService? account; // null in demo mode

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  static const Color _pink = Color(0xFFFF2E93);

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _bezig = false;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Controleert het formulier. Geeft een foutmelding terug, of null als
  /// alles klopt.
  String? _controleer() {
    final naam = _nameController.text.trim();
    final gebruikersnaam =
        _usernameController.text.trim().toLowerCase().replaceFirst('@', '');
    if (naam.isEmpty ||
        gebruikersnaam.isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      return 'Vul alle velden in.';
    }
    if (naam.length < 2 || naam.length > 30) {
      return 'Je naam moet 2 tot 30 tekens zijn.';
    }
    if (!AccountService.gebruikersnaamRegel.hasMatch(gebruikersnaam)) {
      return 'Gebruikersnaam: 3–20 kleine letters, cijfers, . of _';
    }
    if (!_emailController.text.contains('@')) {
      return 'Vul een geldig e-mailadres in.';
    }
    if (_passwordController.text.length < 8) {
      return 'Kies een wachtwoord van minstens 8 tekens.';
    }
    return null;
  }

  Future<void> _onGetStarted() async {
    final fout = _controleer();
    if (fout != null) {
      _toonMelding(fout);
      return;
    }

    // Met backend: account echt aanmaken bij Supabase.
    // In demomodus (geen backend) gaat de app gewoon door.
    final account = widget.account;
    if (account != null) {
      setState(() => _bezig = true);
      try {
        await account.registreer(
          email: _emailController.text,
          wachtwoord: _passwordController.text,
          gebruikersnaam: _usernameController.text.replaceFirst('@', ''),
          weergavenaam: _nameController.text,
        );
      } on VriendenFout catch (e) {
        _toonMelding(e.melding);
        return;
      } finally {
        if (mounted) setState(() => _bezig = false);
      }
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => MainNavigation(
          vriendenRepository: widget.vriendenRepository,
          account: widget.account,
        )),
      (route) => false,
    );
  }

  void _toonMelding(String tekst) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tekst)));
  }

  @override
  Widget build(BuildContext context) {
    final double sh = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF4A4078),
              Color(0xFF120B2E),
              Color(0xFF120B2E),
            ],
            stops: [0.15, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),

                    // ---------- Back ----------
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back_ios_new,
                              size: 18, color: Colors.white70),
                          SizedBox(width: 10),
                          Text('Back', style: _serif16),
                        ],
                      ),
                    ),

                    SizedBox(height: sh * 0.20),

                    // ---------- Title ----------
                    const Text(
                      'Create Your Account',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),

                    SizedBox(height: sh * 0.06),

                    // ---------- Fields ----------
                    _field(controller: _nameController, hint: 'Enter full name'),
                    const SizedBox(height: 24),
                    _field(
                      controller: _usernameController,
                      hint: 'Username (friends find you with this)',
                    ),
                    const SizedBox(height: 24),
                    _field(
                      controller: _emailController,
                      hint: 'Enter email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 24),
                    _field(
                      controller: _passwordController,
                      hint: 'Enter Password',
                      obscure: true,
                    ),

                    SizedBox(height: sh * 0.08),

                    // ---------- Get Started button ----------
                    Center(
                      child: SizedBox(
                        width: 300,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: _bezig ? null : _onGetStarted,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF6B6B6B),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _bezig
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 3, color: _pink),
                                )
                              : const Text(
                                  'Get Started',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Georgia',
                                    fontFamilyFallback: ['serif'],
                                    color: Color(0xFF6B6B6B),
                                  ),
                                ),
                        ),
                      ),
                    ),

                    SizedBox(height: sh * 0.06),

                    // ---------- Sign in with ----------
                    const Row(
                      children: [
                        Expanded(
                            child:
                                Divider(color: Colors.white, thickness: 1.2)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text('Sign up with', style: _serif13),
                        ),
                        Expanded(
                            child:
                                Divider(color: Colors.white, thickness: 1.2)),
                      ],
                    ),

                    const SizedBox(height: 26),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            // TODO: Google sign up
                          },
                          child: _googleIcon(),
                        ),
                        const SizedBox(width: 50),
                        GestureDetector(
                          onTap: () {
                            // TODO: Apple sign up
                          },
                          child: _appleIcon(),
                        ),
                      ],
                    ),

                    SizedBox(height: sh * 0.05),

                    // ---------- Log in link ----------
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Already have an account ?  ',
                              style: _serif13),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LoginPage(
                                    vriendenRepository:
                                        widget.vriendenRepository,
                                    account: widget.account,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Log in',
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

  // ---------- White text field ----------
  Widget _field({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    TextInputType? keyboardType,
  }) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFF8E8E8E), width: 2),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.black87, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: Color(0xFF8E8E8E),
            fontSize: 15,
            fontFamily: 'Georgia',
            fontFamilyFallback: ['serif'],
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        ),
      ),
    );
  }

  // Google logo. Put google.png in assets/images/ for the real logo.
  Widget _googleIcon() {
    return Image.asset(
      'assets/images/google.png',
      width: 42,
      height: 42,
      errorBuilder: (context, error, stackTrace) => ShaderMask(
        shaderCallback: (rect) => const LinearGradient(
          colors: [
            Color(0xFFEA4335),
            Color(0xFFFBBC05),
            Color(0xFF34A853),
            Color(0xFF4285F4),
          ],
        ).createShader(rect),
        child: const Text(
          'G',
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // Apple logo. Put apple.png in assets/images/ for the real logo.
  Widget _appleIcon() {
    return Image.asset(
      'assets/images/apple.png',
      width: 42,
      height: 42,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.apple, size: 46, color: Colors.black),
    );
  }
}
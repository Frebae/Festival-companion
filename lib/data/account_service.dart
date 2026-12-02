import 'package:supabase_flutter/supabase_flutter.dart';

import 'vrienden_repository.dart';

/// Inloggen en registreren via Supabase Auth (e-mail + wachtwoord).
///
/// Het e-mailadres is alleen om in te loggen. Andere gebruikers zien het
/// nooit; ze vinden je via je gebruikersnaam.
class AccountService {
  GoTrueClient get _auth => Supabase.instance.client.auth;

  /// Toegestaan in een gebruikersnaam: kleine letters, cijfers, . en _
  static final RegExp gebruikersnaamRegel = RegExp(r'^[a-z0-9._]{3,20}$');

  bool get isIngelogd => _auth.currentUser != null;

  String get mijnGebruikersnaam =>
      (_auth.currentUser?.userMetadata?['username'] as String?) ?? '';

  Stream<AuthState> get veranderingen => _auth.onAuthStateChange;

  Future<void> registreer({
    required String email,
    required String wachtwoord,
    required String gebruikersnaam,
    required String weergavenaam,
  }) async {
    try {
      final antwoord = await _auth.signUp(
        email: email.trim(),
        password: wachtwoord,
        data: {
          'username': gebruikersnaam.trim().toLowerCase(),
          'display_name': weergavenaam.trim(),
        },
      );
      if (antwoord.session == null) {
        throw const VriendenFout(
            'Account aangemaakt. Bevestig je e-mailadres via de link in je mail en log daarna in.');
      }
    } on AuthException catch (e) {
      throw VriendenFout(_vertaal(e));
    }
  }

  Future<void> login({required String email, required String wachtwoord}) async {
    try {
      await _auth.signInWithPassword(email: email.trim(), password: wachtwoord);
    } on AuthException catch (e) {
      throw VriendenFout(_vertaal(e));
    }
  }

  Future<void> uitloggen() => _auth.signOut();

  static String _vertaal(AuthException e) {
    final m = e.message.toLowerCase();
    // De database weigert het profiel als de gebruikersnaam al bestaat.
    if (m.contains('database error')) {
      return 'Deze gebruikersnaam is al bezet. Kies een andere.';
    }
    if (m.contains('invalid login')) return 'E-mailadres of wachtwoord klopt niet.';
    if (m.contains('already registered')) {
      return 'Er bestaat al een account met dit e-mailadres.';
    }
    if (m.contains('password')) return 'Kies een wachtwoord van minstens 8 tekens.';
    if (m.contains('email not confirmed')) {
      return 'Bevestig eerst je e-mailadres via de link in je mail.';
    }
    if (m.contains('rate limit')) return 'Te veel pogingen. Probeer het later opnieuw.';
    return 'Het lukt niet: ${e.message}';
  }
}

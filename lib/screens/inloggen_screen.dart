import 'package:material_ui/material_ui.dart';

import '../data/account_service.dart';
import '../data/vrienden_repository.dart';
import '../theme/app_theme.dart';

/// Inloggen of een account maken. Alleen nodig voor "Vrienden";
/// de rest van de app werkt zonder account.
class InloggenScreen extends StatefulWidget {
  const InloggenScreen({super.key, required this.account});

  final AccountService account;

  @override
  State<InloggenScreen> createState() => _InloggenScreenState();
}

class _InloggenScreenState extends State<InloggenScreen> {
  final _formulier = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _wachtwoord = TextEditingController();
  final _gebruikersnaam = TextEditingController();
  final _weergavenaam = TextEditingController();

  bool _nieuwAccount = false;
  bool _bezig = false;
  String? _melding;

  @override
  void dispose() {
    _email.dispose();
    _wachtwoord.dispose();
    _gebruikersnaam.dispose();
    _weergavenaam.dispose();
    super.dispose();
  }

  Future<void> _verstuur() async {
    if (!_formulier.currentState!.validate()) return;
    setState(() {
      _bezig = true;
      _melding = null;
    });
    try {
      if (_nieuwAccount) {
        await widget.account.registreer(
          email: _email.text,
          wachtwoord: _wachtwoord.text,
          gebruikersnaam: _gebruikersnaam.text,
          weergavenaam: _weergavenaam.text,
        );
      } else {
        await widget.account.login(email: _email.text, wachtwoord: _wachtwoord.text);
      }
      // Gelukt: het Vrienden-scherm wisselt vanzelf naar je vrienden.
    } on VriendenFout catch (e) {
      if (mounted) setState(() => _melding = e.melding);
    } finally {
      if (mounted) setState(() => _bezig = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tekst = Theme.of(context).textTheme;
    return Form(
      key: _formulier,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_nieuwAccount ? 'Account maken' : 'Inloggen', style: tekst.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Om vrienden toe te voegen heb je een account nodig. Je e-mailadres '
            'gebruiken we alleen om in te loggen. Vrienden vinden je via je '
            'gebruikersnaam.',
            style: tekst.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (_nieuwAccount) ...[
            TextFormField(
              controller: _gebruikersnaam,
              decoration: const InputDecoration(
                labelText: 'Gebruikersnaam',
                helperText: '3–20 tekens: kleine letters, cijfers, . of _',
                prefixText: '@',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  AccountService.gebruikersnaamRegel.hasMatch((v ?? '').trim().toLowerCase())
                      ? null
                      : 'Gebruik 3–20 kleine letters, cijfers, . of _',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weergavenaam,
              maxLength: 30,
              decoration: const InputDecoration(
                labelText: 'Weergavenaam (zien je vrienden)',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Minstens 2 tekens' : null,
            ),
            const SizedBox(height: 8),
          ],
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'E-mailadres',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || !v.contains('@')) ? 'Vul een e-mailadres in' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _wachtwoord,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Wachtwoord',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || v.length < 8) ? 'Minstens 8 tekens' : null,
          ),
          if (_melding != null) ...[
            const SizedBox(height: 16),
            Text(_melding!,
                style: const TextStyle(
                    fontSize: 15, color: GalacticColors.accentNeonOrange)),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _bezig ? null : _verstuur,
            child: _bezig
                ? const SizedBox(
                    width: 24, height: 24,
                    child: CircularProgressIndicator(strokeWidth: 3))
                : Text(_nieuwAccount ? 'Account maken' : 'Inloggen'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _bezig
                ? null
                : () => setState(() {
                      _nieuwAccount = !_nieuwAccount;
                      _melding = null;
                    }),
            child: Text(_nieuwAccount
                ? 'Ik heb al een account'
                : 'Nog geen account? Maak er een'),
          ),
        ],
      ),
    );
  }
}

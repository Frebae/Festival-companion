import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../data/account_service.dart';
import '../data/vrienden_repository.dart';
import '../models/vriendschap.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_label.dart';
import '../widgets/gebruiker_kaart.dart';
import 'welcome_page.dart';

/// Scherm 'Vrienden': zoek gebruikers en bekijk je vrienden.
///
/// Met Supabase: je echte vrienden (inloggen gebeurt bij het opstarten
/// van de app, op de login- en registreerpagina).
/// Zonder Supabase: demomodus met fictieve accounts (zie het oranje label).
class VriendenScreen extends StatefulWidget {
  const VriendenScreen({super.key, required this.repository, this.account});

  final VriendenRepository repository;

  /// Null in demomodus (dan is er geen login).
  final AccountService? account;

  @override
  State<VriendenScreen> createState() => _VriendenScreenState();
}

class _VriendenScreenState extends State<VriendenScreen> {
  StreamSubscription<Object>? _authLuisteraar;

  @override
  void initState() {
    super.initState();
    // Opnieuw tekenen bij in- en uitloggen.
    _authLuisteraar = widget.account?.veranderingen.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _authLuisteraar?.cancel();
    super.dispose();
  }

  /// Uitloggen en terug naar het welkomstscherm.
  Future<void> _uitloggen() async {
    await widget.account?.uitloggen();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => WelcomePage(
          vriendenRepository: widget.repository,
          account: widget.account,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final ingelogd = account == null || account.isIngelogd;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vrienden'),
        actions: [
          if (account != null && account.isIngelogd)
            TextButton.icon(
              onPressed: _uitloggen,
              icon: const Icon(Icons.logout, color: GalacticColors.textMuted),
              label: const Text('Uitloggen',
                  style: TextStyle(color: GalacticColors.textMuted)),
            ),
        ],
      ),
      body: ingelogd
          ? _VriendenLijst(
              // Nieuwe sleutel na inloggen: alles wordt opnieuw geladen.
              key: ValueKey(account?.mijnGebruikersnaam),
              repository: widget.repository,
              mijnGebruikersnaam: account?.mijnGebruikersnaam,
            )
          : _NietIngelogd(onInloggen: _uitloggen),
    );
  }
}

/// De inhoud van het scherm als je ingelogd bent (of in de demo).
class _VriendenLijst extends StatefulWidget {
  const _VriendenLijst({
    super.key,
    required this.repository,
    this.mijnGebruikersnaam,
  });

  final VriendenRepository repository;
  final String? mijnGebruikersnaam;

  @override
  State<_VriendenLijst> createState() => _VriendenLijstState();
}

class _VriendenLijstState extends State<_VriendenLijst> {
  final TextEditingController _zoekVeld = TextEditingController();
  String _zoekterm = '';
  Timer? _wachtTimer;

  List<ZoekResultaat> _resultaten = [];
  bool _bezigMetZoeken = false;

  VriendenOverzicht _overzicht =
      const VriendenOverzicht(vrienden: [], binnenkomend: []);
  bool _laden = true;
  String? _fout;

  VriendenRepository get _repo => widget.repository;

  @override
  void initState() {
    super.initState();
    _laadOverzicht();
  }

  @override
  void dispose() {
    _wachtTimer?.cancel();
    _zoekVeld.dispose();
    super.dispose();
  }

  Future<void> _laadOverzicht() async {
    try {
      final overzicht = await _repo.overzicht();
      if (!mounted) return;
      setState(() {
        _overzicht = overzicht;
        _fout = null;
        _laden = false;
      });
    } on VriendenFout catch (e) {
      if (!mounted) return;
      setState(() {
        _fout = e.melding;
        _laden = false;
      });
    }
  }

  /// Wordt aangeroepen bij elke letter die je typt.
  /// We wachten even tot je stopt met typen, zodat we niet bij elke
  /// letter de server vragen.
  void _zoektermVeranderd(String waarde) {
    setState(() => _zoekterm = waarde);
    _wachtTimer?.cancel();
    if (_genoegTekens) {
      _wachtTimer = Timer(const Duration(milliseconds: 300), _zoek);
    } else {
      setState(() => _resultaten = []);
    }
  }

  bool get _genoegTekens =>
      _zoekterm.trim().replaceFirst('@', '').length >= _repo.minimaleZoeklengte;

  Future<void> _zoek() async {
    final term = _zoekterm;
    setState(() => _bezigMetZoeken = true);
    try {
      final resultaten = await _repo.zoek(term);
      // Alleen tonen als de zoekterm intussen niet veranderd is.
      if (!mounted || term != _zoekterm) return;
      setState(() {
        _resultaten = resultaten;
        _fout = null;
      });
    } on VriendenFout catch (e) {
      if (mounted) setState(() => _fout = e.melding);
    } finally {
      if (mounted) setState(() => _bezigMetZoeken = false);
    }
  }

  /// Voert een actie uit, laat het resultaat zien en ververst het scherm.
  Future<void> _voerUit(Future<Object?> Function() actie, {String? gelukt}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final resultaat = await actie();
      final tekst = resultaat is String ? resultaat : gelukt;
      if (tekst != null) messenger.showSnackBar(SnackBar(content: Text(tekst)));
    } on VriendenFout catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(e.melding),
        backgroundColor: GalacticColors.accentNeonOrange,
      ));
    }
    await _laadOverzicht();
    if (_genoegTekens) await _zoek();
  }

  /// De knop of het label naast een zoekresultaat.
  Widget _actieVoor(ZoekResultaat resultaat) {
    switch (resultaat.relatie) {
      case Relatie.vriend:
        return const _Label(tekst: 'Vriend', icoon: Icons.check_circle);
      case Relatie.verzoekVerstuurd:
        return const _Label(tekst: 'Verzoek verstuurd', icoon: Icons.schedule_send);
      case Relatie.verzoekOntvangen:
        return const _Label(tekst: 'Wil jouw vriend worden', icoon: Icons.mail);
      case Relatie.geen:
        return FilledButton.icon(
          onPressed: () => _voerUit(() => _repo.stuurVerzoek(resultaat.gebruiker)),
          style: _knopStijl,
          icon: const Icon(Icons.person_add),
          label: const Text('Toevoegen'),
        );
    }
  }

  /// Accepteren en weigeren bij een binnenkomend verzoek.
  Widget _verzoekKnoppen(Vriendschapsverzoek verzoek) {
    final naam = verzoek.van.weergavenaam;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton(
          onPressed: () => _voerUit(
              () => _repo.beantwoordVerzoek(verzoek.id, accepteren: true),
              gelukt: 'Jij en $naam zijn nu vrienden.'),
          style: _knopStijl,
          child: const Text('Accepteren'),
        ),
        OutlinedButton(
          onPressed: () => _voerUit(
              () => _repo.beantwoordVerzoek(verzoek.id, accepteren: false),
              gelukt: 'Verzoek van $naam geweigerd.'),
          style: OutlinedButton.styleFrom(
            foregroundColor: GalacticColors.textLight,
            minimumSize: const Size(48, 48),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          child: const Text('Weigeren'),
        ),
      ],
    );
  }

  static final ButtonStyle _knopStijl = FilledButton.styleFrom(
    backgroundColor: GalacticColors.primaryNeonPink,
    foregroundColor: GalacticColors.textLight,
    minimumSize: const Size(48, 48),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  );

  @override
  Widget build(BuildContext context) {
    final tekst = Theme.of(context).textTheme;
    final isZoeken = _zoekterm.trim().isNotEmpty;
    final vrienden = _overzicht.vrienden;
    final verzoeken = _overzicht.binnenkomend;

    return RefreshIndicator(
      onRefresh: _laadOverzicht,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_repo.isDemo) ...[
            const DemoLabel(
              tekst: 'Demo – er is geen backend gekoppeld. Deze accounts zijn '
                  'verzonnen en er wordt niets verstuurd.',
            ),
            const SizedBox(height: 16),
          ],
          if (widget.mijnGebruikersnaam != null &&
              widget.mijnGebruikersnaam!.isNotEmpty) ...[
            Text('Ingelogd als @${widget.mijnGebruikersnaam}', style: tekst.bodyMedium),
            const SizedBox(height: 12),
          ],
          if (_fout != null) ...[
            Text(_fout!,
                style: const TextStyle(
                    fontSize: 15, color: GalacticColors.accentNeonOrange)),
            const SizedBox(height: 12),
          ],

          // --- Zoekveld ---
          TextField(
            controller: _zoekVeld,
            onChanged: _zoektermVeranderd,
            style: const TextStyle(fontSize: 17, color: GalacticColors.textLight),
            decoration: InputDecoration(
              hintText: 'Zoek op gebruikersnaam',
              prefixIcon: const Icon(Icons.search),
              // Kruisje om het zoekveld leeg te maken.
              suffixIcon: isZoeken
                  ? IconButton(
                      tooltip: 'Zoekveld leegmaken',
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _zoekVeld.clear();
                        _zoektermVeranderd('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: GalacticColors.surfaceCard,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: GalacticColors.accentCyan, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- Zoekresultaten (alleen tijdens het zoeken) ---
          if (isZoeken) ...[
            Text('Zoekresultaten', style: tekst.titleLarge),
            const SizedBox(height: 12),
            if (!_genoegTekens)
              Text('Typ minstens ${_repo.minimaleZoeklengte} tekens.',
                  style: tekst.bodyLarge)
            else if (_bezigMetZoeken && _resultaten.isEmpty)
              const Center(child: CircularProgressIndicator())
            else if (_resultaten.isEmpty)
              const _GeenResultaten()
            else
              for (final r in _resultaten)
                GebruikerKaart(gebruiker: r.gebruiker, actie: _actieVoor(r)),
            const SizedBox(height: 24),
          ],

          // --- Binnenkomende verzoeken ---
          if (verzoeken.isNotEmpty) ...[
            Text('Verzoeken (${verzoeken.length})', style: tekst.titleLarge),
            const SizedBox(height: 12),
            for (final v in verzoeken)
              GebruikerKaart(gebruiker: v.van, actie: _verzoekKnoppen(v)),
            const SizedBox(height: 24),
          ],

          // --- Overzicht van je vrienden ---
          Text('Mijn vrienden (${vrienden.length})', style: tekst.titleLarge),
          const SizedBox(height: 12),
          if (_laden)
            const Center(child: CircularProgressIndicator())
          else if (vrienden.isEmpty)
            Text('Je hebt nog geen vrienden. Zoek iemand op gebruikersnaam.',
                style: tekst.bodyLarge),
          for (final g in vrienden) GebruikerKaart(gebruiker: g),
        ],
      ),
    );
  }
}

/// Klein label in plaats van een knop, bijvoorbeeld 'Verzoek verstuurd'.
class _Label extends StatelessWidget {
  final String tekst;
  final IconData icoon;

  const _Label({required this.tekst, required this.icoon});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: GalacticColors.accentCyan, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icoon, size: 20, color: GalacticColors.accentCyan),
          const SizedBox(width: 6),
          // Flexible: op een heel smal scherm wordt de tekst afgekapt
          // in plaats van buiten de kaart te lopen.
          Flexible(
            child: Text(
              tekst,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: GalacticColors.accentCyan,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Melding als niemand aan de zoekopdracht voldoet.
class _GeenResultaten extends StatelessWidget {
  const _GeenResultaten();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: GalacticColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GalacticColors.accentNeonOrange, width: 2),
      ),
      child: const Column(
        children: [
          Icon(Icons.person_search, size: 40, color: GalacticColors.accentNeonOrange),
          SizedBox(height: 8),
          Text(
            'Geen gebruikers gevonden',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: GalacticColors.textLight,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Controleer de spelling of probeer een andere gebruikersnaam.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: GalacticColors.textMuted),
          ),
        ],
      ),
    );
  }
}
/// Komt alleen voor als je sessie verlopen is: stuur terug naar inloggen.
class _NietIngelogd extends StatelessWidget {
  const _NietIngelogd({required this.onInloggen});

  final VoidCallback onInloggen;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Je bent uitgelogd. Log opnieuw in om je vrienden te zien.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, color: GalacticColors.textLight),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onInloggen, child: const Text('Inloggen')),
          ],
        ),
      ),
    );
  }
}

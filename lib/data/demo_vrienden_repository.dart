import '../models/gebruiker.dart';
import '../models/vriendschap.dart';
import 'dummy_gebruikers.dart';
import 'vrienden_repository.dart';

/// DEMO-versie: fictieve accounts uit dummy_gebruikers.dart.
/// Er is geen account en er wordt niets verstuurd of opgeslagen.
/// Na het sluiten van de app is alles weer zoals in het begin.
class DemoVriendenRepository implements VriendenRepository {
  // Kopieën, zodat we ze in de demo kunnen veranderen.
  final Set<String> _vriendIds = {...dummyVriendIds};
  final Set<String> _verstuurd = {};
  final Set<String> _binnenkomend = {...dummyVerzoekIds};

  @override
  bool get isDemo => true;

  @override
  int get minimaleZoeklengte => 1;

  Relatie _relatieMet(Gebruiker g) {
    if (_vriendIds.contains(g.id)) return Relatie.vriend;
    if (_verstuurd.contains(g.id)) return Relatie.verzoekVerstuurd;
    if (_binnenkomend.contains(g.id)) return Relatie.verzoekOntvangen;
    return Relatie.geen;
  }

  @override
  Future<List<ZoekResultaat>> zoek(String zoekterm) async {
    final term = zoekterm.trim().toLowerCase().replaceFirst('@', '');
    if (term.isEmpty) return [];
    return dummyGebruikers
        .where((g) =>
            g.gebruikersnaam.toLowerCase().contains(term) ||
            g.weergavenaam.toLowerCase().contains(term))
        .map((g) => ZoekResultaat(gebruiker: g, relatie: _relatieMet(g)))
        .toList();
  }

  @override
  Future<String> stuurVerzoek(Gebruiker gebruiker) async {
    _verstuurd.add(gebruiker.id);
    return 'Demo: verzoek naar ${gebruiker.weergavenaam} staat klaar. Er is niets echt verstuurd.';
  }

  @override
  Future<VriendenOverzicht> overzicht() async {
    return VriendenOverzicht(
      vrienden: dummyGebruikers.where((g) => _vriendIds.contains(g.id)).toList(),
      binnenkomend: dummyGebruikers
          .where((g) => _binnenkomend.contains(g.id))
          .map((g) => Vriendschapsverzoek(id: g.id, van: g))
          .toList(),
    );
  }

  @override
  Future<void> beantwoordVerzoek(String verzoekId,
      {required bool accepteren}) async {
    _binnenkomend.remove(verzoekId);
    if (accepteren) _vriendIds.add(verzoekId);
  }
}

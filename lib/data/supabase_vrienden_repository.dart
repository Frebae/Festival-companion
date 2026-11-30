import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/gebruiker.dart';
import '../models/vriendschap.dart';
import 'vrienden_repository.dart';

/// Echte versie: praat met Supabase.
///
/// Alles gaat via databasefuncties (rpc). Die controleren op de server
/// wie je bent en of je iets mag. Deze klasse bevat dus GEEN beveiliging;
/// alleen vertaling tussen Dart en de database.
class SupabaseVriendenRepository implements VriendenRepository {
  SupabaseClient get _db => Supabase.instance.client;

  @override
  bool get isDemo => false;

  /// De server zoekt pas vanaf 3 tekens (geen lijst met alle gebruikers).
  @override
  int get minimaleZoeklengte => 3;

  @override
  Future<List<ZoekResultaat>> zoek(String zoekterm) async {
    final rijen = await _rpc('search_users', {'p_query': zoekterm}) as List<dynamic>;
    return rijen.map((r) {
      final rij = r as Map<String, dynamic>;
      return ZoekResultaat(
        gebruiker: _naarGebruiker(rij),
        relatie: switch (rij['relation']) {
          'friend' => Relatie.vriend,
          'outgoing' => Relatie.verzoekVerstuurd,
          'incoming' => Relatie.verzoekOntvangen,
          _ => Relatie.geen,
        },
      );
    }).toList();
  }

  @override
  Future<String> stuurVerzoek(Gebruiker gebruiker) async {
    final status =
        await _rpc('send_friend_request', {'p_user_id': gebruiker.id}) as String;
    switch (status) {
      case 'verstuurd':
        return 'Verzoek verstuurd naar ${gebruiker.weergavenaam}.';
      case 'al_vrienden':
        throw const VriendenFout('Jullie zijn al vrienden.');
      case 'al_verstuurd':
        throw const VriendenFout('Je hebt al een verzoek gestuurd.');
      case 'verzoek_van_hen_open':
        throw VriendenFout(
            '${gebruiker.weergavenaam} heeft jou al een verzoek gestuurd. Accepteer het bij Verzoeken.');
      case 'te_veel_open_verzoeken':
        throw const VriendenFout(
            'Je hebt te veel openstaande verzoeken. Wacht tot er een paar zijn beantwoord.');
      case 'eigen_account':
        throw const VriendenFout('Je kunt jezelf niet toevoegen.');
      default:
        throw const VriendenFout('Deze gebruiker bestaat niet (meer).');
    }
  }

  @override
  Future<VriendenOverzicht> overzicht() async {
    final rijen = await _rpc('get_my_friendships') as List<dynamic>;
    final vrienden = <Gebruiker>[];
    final binnenkomend = <Vriendschapsverzoek>[];
    for (final r in rijen) {
      final rij = r as Map<String, dynamic>;
      if (rij['kind'] == 'friend') {
        vrienden.add(_naarGebruiker(rij));
      } else if (rij['kind'] == 'incoming') {
        binnenkomend.add(Vriendschapsverzoek(
          id: rij['request_id'] as String,
          van: _naarGebruiker(rij),
        ));
      }
      // Uitgaande verzoeken zie je bij de zoekresultaten ("Verzoek verstuurd").
    }
    return VriendenOverzicht(vrienden: vrienden, binnenkomend: binnenkomend);
  }

  @override
  Future<void> beantwoordVerzoek(String verzoekId, {required bool accepteren}) =>
      _rpc('respond_to_friend_request',
          {'p_request_id': verzoekId, 'p_accept': accepteren});

  // ------------------------------------------------------------------
  // Hulpfuncties
  // ------------------------------------------------------------------

  static Gebruiker _naarGebruiker(Map<String, dynamic> rij) => Gebruiker(
        id: rij['user_id'] as String,
        weergavenaam: rij['display_name'] as String,
        gebruikersnaam: rij['username'] as String,
      );

  /// Roept een databasefunctie aan en zet fouten om in een nette melding.
  Future<dynamic> _rpc(String functie, [Map<String, dynamic>? params]) async {
    try {
      return await _db.rpc(functie, params: params);
    } on PostgrestException catch (e) {
      if (e.message.contains('te_veel_pogingen')) {
        throw const VriendenFout('Te veel pogingen. Wacht even en probeer het opnieuw.');
      }
      if (e.message.contains('niet_ingelogd')) {
        throw const VriendenFout('Je bent niet ingelogd. Log opnieuw in.');
      }
      if (e.message.contains('verzoek_niet_gevonden')) {
        throw const VriendenFout('Dit verzoek bestaat niet meer.');
      }
      throw const VriendenFout('Er ging iets mis op de server. Probeer het opnieuw.');
    } on AuthException {
      throw const VriendenFout('Je bent uitgelogd. Log opnieuw in.');
    } catch (_) {
      throw const VriendenFout(
          'Geen verbinding met de server. Controleer je internet en probeer het opnieuw.');
    }
  }
}

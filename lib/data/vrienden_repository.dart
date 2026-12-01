import '../models/gebruiker.dart';
import '../models/vriendschap.dart';

/// Fout met een melding die je direct aan de gebruiker kunt laten zien.
class VriendenFout implements Exception {
  final String melding;
  const VriendenFout(this.melding);

  @override
  String toString() => melding;
}

/// Alles rond vrienden zoeken en toevoegen.
///
/// Er zijn twee versies, net als bij ActRepository:
///  * SupabaseVriendenRepository – echte accounts in de database
///  * DemoVriendenRepository     – fictieve accounts, alleen in het geheugen
/// Het Vrienden-scherm werkt met allebei.
abstract class VriendenRepository {
  bool get isDemo;

  /// Vanaf hoeveel tekens er gezocht wordt.
  int get minimaleZoeklengte;

  Future<List<ZoekResultaat>> zoek(String zoekterm);

  /// Stuurt een verzoek. Geeft een bevestiging terug of gooit VriendenFout.
  Future<String> stuurVerzoek(Gebruiker gebruiker);

  Future<VriendenOverzicht> overzicht();

  Future<void> beantwoordVerzoek(String verzoekId, {required bool accepteren});
}

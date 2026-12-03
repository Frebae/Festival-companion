import 'gebruiker.dart';

/// Hoe ik met iemand verbonden ben.
enum Relatie { geen, vriend, verzoekVerstuurd, verzoekOntvangen }

/// Eén gevonden gebruiker bij het zoeken.
class ZoekResultaat {
  final Gebruiker gebruiker;
  final Relatie relatie;

  const ZoekResultaat({required this.gebruiker, required this.relatie});
}

/// Een vriendschapsverzoek dat iemand naar mij heeft gestuurd.
class Vriendschapsverzoek {
  final String id;
  final Gebruiker van;

  const Vriendschapsverzoek({required this.id, required this.van});
}

/// Alles wat het Vrienden-scherm laat zien (behalve zoekresultaten).
class VriendenOverzicht {
  final List<Gebruiker> vrienden;
  final List<Vriendschapsverzoek> binnenkomend;

  const VriendenOverzicht({required this.vrienden, required this.binnenkomend});
}

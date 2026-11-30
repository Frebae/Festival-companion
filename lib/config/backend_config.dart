import 'dart:convert';

/// Instellingen voor de Supabase-backend.
///
/// Deze waarden staan NIET in de code, maar geef je mee bij het starten:
///
///   flutter run -d chrome --dart-define-from-file=dart_defines.json
///
/// De publishable key (vroeger "anon key") mag in een app staan: de
/// beveiliging zit in de Row Level Security van de database.
/// Zet hier NOOIT de secret key of service_role key. Die omzeilt alle
/// beveiliging; de app weigert zo'n sleutel daarom.
///
/// Zonder deze waarden draait het tabblad "Vrienden" in demomodus.
class BackendConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get isIngesteld =>
      supabaseUrl.isNotEmpty &&
      supabaseKey.isNotEmpty &&
      !isGeheimeSleutel(supabaseKey);

  /// Herkent een geheime sleutel die nooit in een app mag staan.
  static bool isGeheimeSleutel(String sleutel) {
    if (sleutel.startsWith('sb_secret_')) return true;
    // Oude sleutels zijn JWT's: kijk welke rol erin staat.
    final delen = sleutel.split('.');
    if (delen.length != 3) return false;
    try {
      final inhoud =
          utf8.decode(base64Url.decode(base64Url.normalize(delen[1])));
      return inhoud.contains('"service_role"');
    } on FormatException {
      return false;
    }
  }
}

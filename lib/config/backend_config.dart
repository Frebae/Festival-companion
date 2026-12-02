import 'dart:convert';

/// Instellingen voor de Supabase-backend van Festival Buddy.
///
/// Hieronder staat ons eigen Supabase-project. Daardoor werkt registreren
/// en vrienden toevoegen meteen met `flutter run`.
///
/// De publishable key mag in de code en op GitHub staan: hij is bedoeld
/// voor apps. De beveiliging zit in de Row Level Security van de database.
/// Zet hier NOOIT de secret key of service_role key. Die omzeilt alle
/// beveiliging; de app weigert zo'n sleutel daarom.
///
/// Een ander project gebruiken (bijv. om te testen)? Geef dan mee:
///   flutter run --dart-define-from-file=dart_defines.json
/// Demomodus zonder backend:
///   flutter run --dart-define=SUPABASE_URL=
class BackendConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://qfazdrkwxjsqimaquycx.supabase.co',
  );
  static const String supabaseKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_pG35vBvs6qfk_5F8WherYA_HTCSkIoo',
  );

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

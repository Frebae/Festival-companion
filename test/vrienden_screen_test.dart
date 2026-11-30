import 'package:festival_buddy/config/backend_config.dart';
import 'package:festival_buddy/data/demo_vrienden_repository.dart';
import 'package:festival_buddy/data/vrienden_repository.dart';
import 'package:festival_buddy/main.dart';
import 'package:festival_buddy/models/gebruiker.dart';
import 'package:festival_buddy/models/vriendschap.dart';
import 'package:festival_buddy/screens/vrienden_screen.dart';
import 'package:festival_buddy/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Zet het scherm neer op een bepaalde breedte (in logische pixels).
Future<void> toonScherm(WidgetTester tester,
    {double breedte = 390, VriendenRepository? repo}) async {
  tester.view.physicalSize = Size(breedte, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: galacticFunkadelicTheme,
    home: VriendenScreen(repository: repo ?? DemoVriendenRepository()),
  ));
  await tester.pumpAndSettle();
}

/// Typt in het zoekveld en wacht tot de zoekopdracht klaar is.
Future<void> zoek(WidgetTester tester, String tekst) async {
  await tester.enterText(find.byType(TextField), tekst);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

/// Nep-repository die net als de echte server pas vanaf 3 tekens zoekt.
class DrieTekensRepository extends DemoVriendenRepository {
  int keerGezocht = 0;
  @override
  int get minimaleZoeklengte => 3;
  @override
  Future<List<ZoekResultaat>> zoek(String zoekterm) {
    keerGezocht++;
    return super.zoek(zoekterm);
  }
}

/// Nep-repository zonder internet.
class OfflineRepository extends DemoVriendenRepository {
  @override
  Future<VriendenOverzicht> overzicht() async =>
      throw const VriendenFout('Geen verbinding met de server.');
}

void main() {
  testWidgets('demo: titel, zoekveld, demolabel, vrienden en verzoek', (tester) async {
    await toonScherm(tester);
    expect(find.text('Vrienden'), findsOneWidget);
    expect(find.text('Zoek op gebruikersnaam'), findsOneWidget);
    expect(find.textContaining('Demo – er is geen backend'), findsOneWidget);
    expect(find.text('Mijn vrienden (3)'), findsOneWidget);
    expect(find.text('Verzoeken (1)'), findsOneWidget);
  });

  testWidgets('zoeken: Toevoegen wordt Verzoek verstuurd', (tester) async {
    await toonScherm(tester);
    await zoek(tester, '@TIES');
    expect(find.text('Ties Orbit'), findsOneWidget);
    await tester.tap(find.text('Toevoegen'));
    await tester.pumpAndSettle();
    expect(find.text('Verzoek verstuurd'), findsOneWidget);
    expect(find.text('Toevoegen'), findsNothing);
  });

  testWidgets('verzoek accepteren maakt een nieuwe vriend', (tester) async {
    await toonScherm(tester);
    await tester.tap(find.text('Accepteren'));
    await tester.pumpAndSettle();
    expect(find.text('Verzoeken (1)'), findsNothing);
    expect(find.text('Mijn vrienden (4)'), findsOneWidget);
  });

  testWidgets('verzoek weigeren haalt het weg', (tester) async {
    await toonScherm(tester);
    await tester.tap(find.text('Weigeren'));
    await tester.pumpAndSettle();
    expect(find.text('Verzoeken (1)'), findsNothing);
    expect(find.text('Mijn vrienden (3)'), findsOneWidget);
  });

  testWidgets('geen resultaat toont een duidelijke melding', (tester) async {
    await toonScherm(tester);
    await zoek(tester, 'bestaatniet');
    expect(find.text('Geen gebruikers gevonden'), findsOneWidget);
  });

  testWidgets('met de echte backend pas zoeken vanaf 3 tekens', (tester) async {
    final repo = DrieTekensRepository();
    await toonScherm(tester, repo: repo);
    await zoek(tester, 'ti');
    expect(find.text('Typ minstens 3 tekens.'), findsOneWidget);
    expect(repo.keerGezocht, 0);
    await zoek(tester, 'ties');
    expect(repo.keerGezocht, 1);
    expect(find.text('Ties Orbit'), findsOneWidget);
  });

  testWidgets('zonder internet: duidelijke melding', (tester) async {
    await toonScherm(tester, repo: OfflineRepository());
    expect(find.text('Geen verbinding met de server.'), findsOneWidget);
  });

  testWidgets('werkt zonder overloop in een smal venster (320 px)', (tester) async {
    await toonScherm(tester, breedte: 320);
    await zoek(tester, 'o');
    await tester.tap(find.text('Toevoegen').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('tabblad Vrienden in de navigatie opent het scherm', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(FestivalBuddyApp(vriendenRepository: DemoVriendenRepository()));
    await tester.tap(find.text('Vrienden'));
    await tester.pumpAndSettle();
    expect(find.text('Zoek op gebruikersnaam'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
  });

  test('geheime Supabase-sleutels worden geweigerd', () {
    expect(BackendConfig.isGeheimeSleutel('sb_secret_abc'), isTrue);
    const serviceRole = 'eyJhbGciOiJIUzI1NiJ9.eyJyb2xlIjoic2VydmljZV9yb2xlIn0.x';
    expect(BackendConfig.isGeheimeSleutel(serviceRole), isTrue);
    expect(BackendConfig.isGeheimeSleutel('sb_publishable_abc'), isFalse);
  });

  test('initialen voor de avatar', () {
    const g = Gebruiker(id: 'x', weergavenaam: 'Luna Vega', gebruikersnaam: 'lunavega');
    expect(g.initialen, 'LV');
  });
}

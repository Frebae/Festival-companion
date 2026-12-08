# Back-end: accounts en vrienden toevoegen

De app werkt met echte accounts in Supabase. Bij het opstarten kom je op
het welkomstscherm en log je in of maak je een account. Daarna kun je:

* uitloggen (rechtsboven op het tabblad Vrienden);
* andere gebruikers zoeken op gebruikersnaam;
* een vriendschapsverzoek sturen;
* verzoeken accepteren of weigeren;
* je vrienden zien.

Het Supabase-project van de groep (`qfazdrkwxjsqimaquycx`) staat al in
`lib/config/backend_config.dart`. Je hoeft dus niets in te stellen.

## Starten

```bash
flutter pub get
flutter run -d chrome
```

Kies **Create Account**. Vul je naam, een gebruikersnaam (3–20 kleine
letters, cijfers, . of _), je e-mailadres en een wachtwoord van minstens
8 tekens in. Vrienden vinden je via je gebruikersnaam. Ben je al eens
ingelogd, dan opent de app meteen; je blijft ingelogd tot je uitlogt.

In demomodus (zie hieronder) kom je met elk e-mailadres en wachtwoord binnen.

Wil je zonder backend werken (demomodus met de fictieve accounts uit
`lib/data/dummy_gebruikers.dart`)? Start dan met:

```bash
flutter run -d chrome --dart-define=SUPABASE_URL=
```

## Het Supabase-project (al gedaan)

Dit is één keer gedaan in het Supabase-dashboard:

1. Project aangemaakt.
2. In de **SQL Editor** de inhoud van
   `supabase/migrations/20261130120000_accounts_en_vrienden.sql` uitgevoerd.
   Verandert de database later, dan maak je een nieuw migratiebestand en voer
   je alleen dat uit.
3. **Authentication > Sign In / Providers > Email**: **Confirm email** uit,
   zodat je meteen na registreren kunt inloggen.

In de code staan alleen de **Project URL** en de **publishable key**. Die mogen
openbaar zijn. Gebruik in de app **nooit** de secret key of de service_role
key; de app weigert die ook.

Een eigen testproject gebruiken kan met `dart_defines.json` (zie
`dart_defines.example.json`):

```bash
flutter run -d chrome --dart-define-from-file=dart_defines.json
```

## Testen met twee accounts

1. Start de app als webserver, zodat je hem in twee vensters kunt openen:
   ```bash
   flutter run -d web-server --web-port 8080
   ```
2. Open `http://localhost:8080` in een normaal venster (account A) en in een
   incognitovenster (account B).
3. Maak in allebei een account aan via **Vrienden > Nog geen account?**.
4. B zoekt de gebruikersnaam van A (minstens 3 tekens) en tikt op **Toevoegen**.
5. A ververst de pagina. Onder **Verzoeken** staat B; tik op **Accepteren**.
6. Nu staan A en B allebei onder **Mijn vrienden**.

Automatische tests (gebruiken de demomodus, geen Supabase nodig):

```bash
flutter test
```

## Hoe het beveiligd is

De beveiliging zit in de **database**, niet in de app.

* **Row Level Security** staat aan op alle tabellen. De app mag alleen lezen,
  en alleen je eigen profiel en de profielen van mensen met wie je een verzoek
  of vriendschap hebt.
* **Wijzigingen** gaan alleen via databasefuncties: `search_users`,
  `send_friend_request`, `respond_to_friend_request` en `get_my_friendships`.
  Die gebruiken `auth.uid()`, dus je kunt niet doen alsof je iemand anders bent.
* **Geen lijst met alle gebruikers.** Zoeken werkt pas vanaf 3 tekens, op het
  begin van de gebruikersnaam, en geeft maximaal 10 resultaten. Een
  e-mailadres zie je nooit.
* **Misbruik beperken:**
  * maximaal 60 zoekopdrachten per minuut;
  * maximaal 20 verzoeken per uur;
  * maximaal 30 openstaande verzoeken.
* **Regels in de database zelf:**
  * je kunt jezelf niet toevoegen;
  * je kunt geen dubbel verzoek sturen, ook niet in omgekeerde richting;
  * alleen de ontvanger kan een verzoek accepteren.
* **Gebruikersnamen** zijn uniek: 3 tot 20 tekens, met kleine letters, cijfers,
  `.` of `_`.

## Bestanden

```
supabase/migrations/20261130120000_accounts_en_vrienden.sql   tabellen, RLS, functies
lib/config/backend_config.dart            Supabase-instellingen (via --dart-define)
lib/models/vriendschap.dart               zoekresultaat, verzoek, overzicht
lib/data/vrienden_repository.dart         interface (zoals ActRepository)
lib/data/supabase_vrienden_repository.dart   echte versie
lib/data/demo_vrienden_repository.dart       demoversie met dummy_gebruikers.dart
lib/data/account_service.dart             registreren, inloggen, uitloggen
lib/screens/welcome_page.dart             welkomstscherm (Log in / Create Account)
lib/screens/login_page.dart               inloggen via Supabase
lib/screens/signup_page.dart              account maken (met gebruikersnaam)
lib/screens/vrienden_screen.dart          Vrienden-tab, nu met echte data
test/vrienden_screen_test.dart            tests
```

## Nog niet gebouwd

* Vriend verwijderen.
* Gebruiker blokkeren.
* Een verstuurd verzoek intrekken.
* Weergavenaam of gebruikersnaam wijzigen.
* Wachtwoord vergeten.

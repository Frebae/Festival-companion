# Back-end: accounts en vrienden toevoegen

Het tabblad **Vrienden** werkt nu met echte accounts in Supabase.
Je kunt:

* een account maken met e-mail, wachtwoord, gebruikersnaam en weergavenaam;
* inloggen en uitloggen;
* andere gebruikers zoeken op gebruikersnaam;
* een vriendschapsverzoek sturen;
* verzoeken accepteren of weigeren;
* je vrienden zien.

Zonder Supabase-instellingen draait het tabblad gewoon in **demomodus**, met de
fictieve accounts uit `lib/data/dummy_gebruikers.dart` en een oranje demolabel.

## Supabase instellen (één keer, door één persoon)

1. Maak een gratis project op [supabase.com](https://supabase.com).
2. Ga naar **SQL Editor**, plak de inhoud van
   `supabase/migrations/20261130120000_accounts_en_vrienden.sql` en klik op **Run**.
3. Ga naar **Authentication > Sign In / Providers**:
   * **Email** moet aan staan.
   * Om te testen met verzonnen e-mailadressen kun je **Confirm email**
     tijdelijk uitzetten.
4. Ga naar **Project Settings > API Keys** en kopieer:
   * de **Project URL**;
   * de **Publishable key** (begint met `sb_publishable_`).

   Gebruik **nooit** de secret key of de service_role key. De app weigert die.
5. Kopieer `dart_defines.example.json` naar `dart_defines.json` en vul de twee
   waarden in. `dart_defines.json` staat in `.gitignore`, dus komt niet in GitHub.
   Deel dit bestand met je groep, bijvoorbeeld via Teams.

## Starten

```bash
flutter pub get
flutter run -d chrome --dart-define-from-file=dart_defines.json
```

In VS Code kun je dit in `.vscode/launch.json` zetten:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Festival Buddy (Supabase)",
      "request": "launch",
      "type": "dart",
      "args": ["--dart-define-from-file=dart_defines.json"]
    }
  ]
}
```

## Testen met twee accounts

1. Start de app als webserver, zodat je hem in twee vensters kunt openen:
   ```bash
   flutter run -d web-server --web-port 8080 --dart-define-from-file=dart_defines.json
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
lib/screens/inloggen_screen.dart          inloggen / account maken
lib/screens/vrienden_screen.dart          Vrienden-tab, nu met echte data
test/vrienden_screen_test.dart            tests
```

## Nog niet gebouwd

* Vriend verwijderen.
* Gebruiker blokkeren.
* Een verstuurd verzoek intrekken.
* Weergavenaam of gebruikersnaam wijzigen.
* Wachtwoord vergeten.

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/backend_config.dart';
import 'data/account_service.dart';
import 'data/demo_vrienden_repository.dart';
import 'data/supabase_vrienden_repository.dart';
import 'data/vrienden_repository.dart';
import 'theme/app_theme.dart';
import 'theme/sos_kleuren.dart';
import 'screens/welcome_page.dart';
import 'screens/home_screen.dart';
import 'screens/crowd_screen.dart';
import 'screens/map_screen.dart';
import 'screens/timetable_screen.dart';
import 'screens/sos_keuze_screen.dart';
import 'screens/vrienden_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Vrienden: echte accounts als Supabase is ingesteld, anders demomodus.
  // Hoe je Supabase instelt staat in docs/backend-accounts-en-vrienden.md
  VriendenRepository vriendenRepository = DemoVriendenRepository();
  AccountService? account;
  if (BackendConfig.isIngesteld) {
    await Supabase.initialize(
      url: BackendConfig.supabaseUrl,
      publishableKey: BackendConfig.supabaseKey,
    );
    vriendenRepository = SupabaseVriendenRepository();
    account = AccountService();
  }

  runApp(FestivalBuddyApp(vriendenRepository: vriendenRepository, account: account));
}

class FestivalBuddyApp extends StatelessWidget {
  const FestivalBuddyApp({super.key, required this.vriendenRepository, this.account});

  final VriendenRepository vriendenRepository;
  final AccountService? account; // null in demomodus

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Festival Buddy - Galactic Funkadelic',
      debugShowCheckedModeBanner: false,
      theme: galacticFunkadelicTheme, // Jullie eigen Galactic thema!
      // Already logged in (for example after Google login)? Go straight to the app.
      home: (account != null &&
              Supabase.instance.client.auth.currentSession != null)
          ? MainNavigation(vriendenRepository: vriendenRepository, account: account)
          : WelcomePage(vriendenRepository: vriendenRepository, account: account),

    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key, required this.vriendenRepository, this.account});

  final VriendenRepository vriendenRepository;
  final AccountService? account;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // De SOS-knop is de laatste knop in de balk, maar geen gewoon tabblad.
  static const int _sosIndex = 5;

  // Al jullie gemaakte schermen op een rij achter de knoppen onderaan
  late final List<Widget> _screens = [
    HomeScreen(onOpenProgram: () => _onTap(1)), // Index 0 (Home)
    const TimetableScreen(), // Index 1 (Programma)
    const CrowdScreen(), // Index 2 (Drukte / Crowd)
    const MapScreen(), // Index 3 (Kaart)
    VriendenScreen(
      repository: widget.vriendenRepository,
      account: widget.account,
    ), // Index 4 (Vrienden)
  ];

  void _onTap(int index) {
    if (index == _sosIndex) {
      // SOS opent een apart scherm bovenop de app.
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SosKeuzeScreen()),
      );
      return;
    }
    setState(() {
      _currentIndex = index; // Schakel naar het scherm waar je op tikt
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: GalacticColors.surfaceCard, // Past bij jullie thema!
        selectedItemColor: GalacticColors.primaryNeonPink, // Neon roze voor actieve tab
        unselectedItemColor: GalacticColors.textMuted,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Programma',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Drukte',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Kaart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group_add),
            label: 'Vrienden',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sos, color: SosKleuren.roodLicht, size: 30),
            label: 'SOS',
          ),
        ],
      ),
    );
  }
}
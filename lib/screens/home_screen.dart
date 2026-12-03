import 'package:material_ui/material_ui.dart';
// If you get an error on the line above, use this one instead:
// import 'package:flutter/material.dart';

// Simple data holder for one event / artist card
class _Event {
  final String name;
  final String date;
  final String? imagePath; // e.g. 'assets/images/artist1.jpg' (optional)
  final Color color;

  const _Event({
    required this.name,
    required this.date,
    this.imagePath,
    required this.color,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _pink = Color(0xFFFF2E93);

  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController =
      PageController(viewportFraction: 0.58, initialPage: 1);

  String _query = '';

  // TODO: replace with your real data / images
  final List<_Event> _nearby = const [
    _Event(name: 'Festival A', date: '7 Feb', color: Color(0xFFE8D9A8)),
    _Event(name: 'Festival B', date: '27 MRT', color: Color(0xFFD9A7C7)),
    _Event(name: 'Festival C', date: '20 Jan', color: Color(0xFFE6B422)),
    _Event(name: 'Festival D', date: '2 Apr', color: Color(0xFF7FA6D9)),
  ];

  final List<_Event> _upcoming = const [
    _Event(name: 'Artist 1', date: '12 Mar', color: Color(0xFFE59AB8)),
    _Event(name: 'Artist 2', date: '19 Mar', color: Color(0xFFE8C98A)),
    _Event(name: 'Artist 3', date: '25 Mar', color: Color(0xFFC9A7E8)),
    _Event(name: 'Artist 4', date: '3 Apr', color: Color(0xFF8AC9E8)),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  List<_Event> _filter(List<_Event> list) {
    if (_query.isEmpty) return list;
    return list
        .where((e) => e.name.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final nearby = _filter(_nearby);
    final upcoming = _filter(_upcoming);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2A1F5C), Color(0xFF140B30)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // ---------- Search bar ----------
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0x26FFFFFF),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Search here',
                        hintStyle:
                            TextStyle(color: Colors.white70, fontSize: 13),
                        prefixIcon: Icon(Icons.search, color: Colors.white70),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ---------- Near By You ----------
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Near By You :',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (nearby.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text('No results',
                        style: TextStyle(color: Colors.white70)),
                  )
                else
                  SizedBox(
                    height: 270,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: nearby.length,
                      itemBuilder: (context, index) {
                        return AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, child) {
                            double distance;
                            if (_pageController.hasClients &&
                                _pageController.position.haveDimensions) {
                              distance =
                                  (_pageController.page ?? 0) - index;
                            } else {
                              distance = 1.0 - index;
                            }
                            final scale =
                                (1 - distance.abs() * 0.2).clamp(0.75, 1.0);
                            return Center(
                              child: Transform.scale(
                                scale: scale.toDouble(),
                                child: child,
                              ),
                            );
                          },
                          child: _buildNearbyCard(nearby[index]),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 28),

                // ---------- Upcoming Events ----------
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Upcoming Events:',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (upcoming.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text('No results',
                        style: TextStyle(color: Colors.white70)),
                  )
                else
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: upcoming.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 18),
                      itemBuilder: (context, index) =>
                          _buildUpcomingCircle(upcoming[index]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Big oval card with date badge ----------
  Widget _buildNearbyCard(_Event event) {
    return GestureDetector(
      onTap: () {
        // TODO: open event details
      },
      child: SizedBox(
        width: 190,
        height: 250,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: _buildImage(event),
              ),
            ),
            Positioned(
              top: -6,
              right: -4,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _pink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  event.date,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Small round avatar with pink border ----------
  Widget _buildUpcomingCircle(_Event event) {
    return GestureDetector(
      onTap: () {
        // TODO: open event / artist details
      },
      child: Container(
        width: 90,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: _pink, width: 3),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(50),
          child: _buildImage(event),
        ),
      ),
    );
  }

  // Shows the image if there is one, otherwise a colored placeholder
  Widget _buildImage(_Event event) {
    if (event.imagePath != null) {
      return Image.asset(event.imagePath!, fit: BoxFit.cover);
    }
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [event.color, event.color.withAlpha(120)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.music_note, color: Colors.white70, size: 40),
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';
// If you get an error on the line above, use this one instead:
// import 'package:flutter/material.dart';

// ---------- Colors (same as the welcome page) ----------
const Color _bgTop = Color(0xFF120830);
const Color _bgBottom = Color(0xFF433A70);
const Color _pink = Color(0xFFFF2E93);
const Color _lilac = Color(0xFFCFC6F5);
const Color _ink = Color(0xFF120830);

// Screens at least this wide get the laptop layout
const double _desktopBreakpoint = 900;

const TextStyle _serif = TextStyle(
  fontFamily: 'Georgia',
  fontFamilyFallback: ['serif'],
);

// ---------- One festival act ----------
class _Act {
  final String name;
  final String time;
  final String stage;
  final String day;
  final String imagePath;

  const _Act(this.name, this.time, this.stage, this.day, this.imagePath);
}

// Sorted by time. Add Saturday / Sunday acts here later.
const List<_Act> _acts = [
  _Act('The Cosmic Grooves', '18:00', 'Galaxy Tent', 'Friday',
      'assets/images/cosmic_grooves.jpg'),
  _Act('Neon Nomads', '18:30', 'Mainstage', 'Friday',
      'assets/images/neon_nomads.jpg'),
  _Act('Lunar Lights', '19:30', 'Galaxy Tent', 'Friday',
      'assets/images/lunar_lights.jpg'),
  _Act('DJ Starlight', '20:00', 'Mainstage', 'Friday',
      'assets/images/dj_starlight.jpg'),
  _Act('Funk Orbit', '23:30', 'Disco Dome', 'Friday',
      'assets/images/funk_orbit.jpg'),
];

const List<String> _stages = ['All', 'Mainstage', 'Galaxy Tent', 'Disco Dome'];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenProgram});

  /// Called when the user taps "View artist" or "See all".
  /// MainNavigation uses it to switch to the Programma tab.
  final VoidCallback? onOpenProgram;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _stage = 'All';
  final Set<String> _favorites = {};

  List<_Act> get _filtered => _stage == 'All'
      ? _acts
      : _acts.where((a) => a.stage == _stage).toList();

  // Search: type an artist or stage name, tap a result to open the program
  void _openSearch() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        String query = '';
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final q = query.trim().toLowerCase();
            final results = q.isEmpty
                ? <_Act>[]
                : _acts
                    .where((a) =>
                        a.name.toLowerCase().contains(q) ||
                        a.stage.toLowerCase().contains(q))
                    .toList();
            return Dialog(
              backgroundColor: const Color(0xFF2A2252),
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Search',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.of(dialogContext).pop(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        autofocus: true,
                        style: const TextStyle(color: Colors.white),
                        cursorColor: _pink,
                        decoration: InputDecoration(
                          hintText: 'Artist or stage',
                          hintStyle: const TextStyle(color: _lilac),
                          prefixIcon:
                              const Icon(Icons.search, color: _lilac),
                          filled: true,
                          fillColor: const Color(0x1FFFFFFF),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (value) =>
                            setDialogState(() => query = value),
                      ),
                      const SizedBox(height: 12),
                      if (q.isNotEmpty && results.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: Text('No results',
                              style: TextStyle(color: _lilac)),
                        ),
                      for (final act in results)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundImage: AssetImage(act.imagePath),
                          ),
                          title: Text(act.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700)),
                          subtitle: Text('${act.time} · ${act.stage}',
                              style: const TextStyle(color: _lilac)),
                          onTap: () {
                            Navigator.of(dialogContext).pop();
                            widget.onOpenProgram?.call();
                          },
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _toggleFavorite(String name) {
    setState(() {
      if (!_favorites.remove(name)) _favorites.add(name);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgTop, _bgTop, _bgBottom],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool desktop = constraints.maxWidth >= _desktopBreakpoint;
              return desktop
                  ? _buildDesktop(constraints.maxWidth)
                  : _buildPhone();
            },
          ),
        ),
      ),
    );
  }

  // =====================================================================
  //  PHONE LAYOUT
  // =====================================================================
  Widget _buildPhone() {
    final acts = _filtered;
    final next = acts.take(2).toList();
    final upcoming = acts.skip(2).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            _buildTopBar(),
            const SizedBox(height: 22),
            _greeting(30),
            const SizedBox(height: 18),
            _buildChips(),
            const SizedBox(height: 24),
            _sectionTitle('On stage next'),
            const SizedBox(height: 14),
            if (next.isEmpty)
              const Text('No acts on this stage yet',
                  style: TextStyle(color: _lilac))
            else
              SizedBox(
                height: 180,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: next.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => _buildNextCard(
                    next[i],
                    width: 270,
                    height: 180,
                    photoW: 96,
                    photoH: 140,
                    titleSize: 19,
                    showButton: i == 0,
                  ),
                ),
              ),
            if (upcoming.isNotEmpty) ...[
              const SizedBox(height: 24),
              _sectionTitle('Upcoming events'),
              const SizedBox(height: 2),
              for (final act in upcoming) _buildRow(act),
            ],
          ],
        ),
      ),
    );
  }

  // =====================================================================
  //  LAPTOP LAYOUT
  // =====================================================================
  Widget _buildDesktop(double width) {
    final acts = _filtered;
    final next = acts.take(2).toList();
    final upcoming = acts.skip(2).toList();

    const double maxContent = 1100;
    const double gap = 20;
    final double content =
        (width < maxContent + 80 ? width - 80 : maxContent);
    final double tileW = (content - gap * 2) / 3;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContent),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: greeting left, buttons right
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _greeting(40)),
                  const SizedBox(width: 28),
                  _circleButton(Icons.search, 'Search', _openSearch),
                  const SizedBox(width: 12),
                  _circleButton(Icons.favorite_border, 'Favorites', () {
                    // TODO: open favorites
                  }),
                  const SizedBox(width: 12),
                  _profileCircle(),
                ],
              ),
              const SizedBox(height: 28),
              _buildChips(),
              const SizedBox(height: 36),
              _sectionTitle('On stage next', size: 26),
              const SizedBox(height: 18),
              if (next.isEmpty)
                const Text('No acts on this stage yet',
                    style: TextStyle(color: _lilac))
              else
                Row(
                  children: [
                    for (int i = 0; i < next.length; i++) ...[
                      if (i > 0) const SizedBox(width: gap),
                      Expanded(
                        child: _buildNextCard(
                          next[i],
                          width: double.infinity,
                          height: 250,
                          photoW: 150,
                          photoH: 218,
                          titleSize: 28,
                          showButton: true,
                        ),
                      ),
                    ],
                    // keep the cards the same size when only one is left
                    if (next.length == 1) ...[
                      const SizedBox(width: gap),
                      const Expanded(child: SizedBox()),
                    ],
                  ],
                ),
              if (upcoming.isNotEmpty) ...[
                const SizedBox(height: 40),
                _sectionTitle('Upcoming events', size: 26),
                const SizedBox(height: 18),
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final act in upcoming) _buildTile(act, tileW),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Tile used in the laptop "Upcoming events" grid
  Widget _buildTile(_Act act, double width) {
    final fav = _favorites.contains(act.name);
    return Container(
      width: width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              width: 84,
              height: 84,
              child: _photo(act.imagePath),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _timePill(act.time),
                const SizedBox(height: 8),
                Text(
                  act.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${act.stage} · ${act.day}',
                  style: _serif.copyWith(color: _lilac, fontSize: 13),
                ),
              ],
            ),
          ),
          _starButton(act.name, fav),
        ],
      ),
    );
  }

  // =====================================================================
  //  SHARED PIECES
  // =====================================================================
  Widget _greeting(double titleSize) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hi, there!',
          style: TextStyle(
            color: Colors.white,
            fontSize: titleSize,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Galactic Funkadelic · Friday',
          style: _serif.copyWith(color: _lilac, fontSize: 14),
        ),
      ],
    );
  }

  Widget _profileCircle() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white60, width: 2),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6E64A8), Color(0xFF2A2252)],
        ),
      ),
      // TODO: show the user's profile photo here
      child: const Icon(Icons.person, color: Colors.white70, size: 24),
    );
  }

  // Phone top bar: profile left, search + favorites right
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _profileCircle(),
        Row(
          children: [
            _circleButton(Icons.search, 'Search', _openSearch),
            const SizedBox(width: 10),
            _circleButton(Icons.favorite_border, 'Favorites', () {
              // TODO: open favorites
            }),
          ],
        ),
      ],
    );
  }

  Widget _circleButton(IconData icon, String label, VoidCallback onTap) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0x1FFFFFFF),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  // Stage filter chips
  Widget _buildChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _stages.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final label = _stages[i];
          final selected = label == _stage;
          return GestureDetector(
            onTap: () => setState(() => _stage = label),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? Colors.white : const Color(0x1FFFFFFF),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                label,
                style: _serif.copyWith(
                  fontSize: 14,
                  color: selected ? _ink : Colors.white,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String text, {double size = 20}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontSize: size,
            fontWeight: FontWeight.w800,
          ),
        ),
        GestureDetector(
          onTap: widget.onOpenProgram,
          child: const Text(
            'See all',
            style: TextStyle(
              color: _pink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _timePill(String time) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _pink,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        time,
        style: const TextStyle(
          color: Color(0xFF1A0B3B),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // Big card with the oval photo (used on phone and laptop)
  Widget _buildNextCard(
    _Act act, {
    required double width,
    required double height,
    required double photoW,
    required double photoH,
    required double titleSize,
    required bool showButton,
  }) {
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A4078), Color(0xFF2A2252)],
        ),
      ),
      child: Stack(
        children: [
          // Oval photo on the right
          Positioned(
            right: 14,
            top: (height - photoH) / 2,
            width: photoW,
            height: photoH,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(photoW / 2),
              child: _photo(act.imagePath),
            ),
          ),
          // Text on the left (never runs under the photo)
          Positioned(
            left: 18,
            top: 18,
            bottom: 18,
            right: photoW + 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _timePill(act.time),
                const SizedBox(height: 10),
                Text(
                  act.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: titleSize,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${act.stage} · ${act.day}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _serif.copyWith(color: Colors.white, fontSize: 12),
                ),
                const Spacer(),
                if (showButton)
                  GestureDetector(
                    onTap: widget.onOpenProgram,
                    child: Container(
                      height: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Text(
                        'View artist',
                        style: _serif.copyWith(
                          color: _ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _starButton(String name, bool fav) {
    return GestureDetector(
      onTap: () => _toggleFavorite(name),
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0x1FFFFFFF),
        ),
        child: Icon(
          fav ? Icons.star : Icons.star_border,
          color: fav ? _pink : Colors.white,
          size: 22,
        ),
      ),
    );
  }

  // Row in the phone "Upcoming events" list
  Widget _buildRow(_Act act) {
    final fav = _favorites.contains(act.name);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 60,
              height: 60,
              child: _photo(act.imagePath),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  act.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${act.day.substring(0, 3)} ${act.time} · ${act.stage}',
                  style: _serif.copyWith(color: _lilac, fontSize: 12),
                ),
              ],
            ),
          ),
          _starButton(act.name, fav),
        ],
      ),
    );
  }

  // Photo with a placeholder if the file is missing
  Widget _photo(String path) {
    return Image.asset(
      path,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => Container(
        color: const Color(0xFF2A2252),
        child: const Icon(Icons.music_note, color: Colors.white54),
      ),
    );
  }
}
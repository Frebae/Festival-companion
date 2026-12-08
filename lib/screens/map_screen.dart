import 'dart:ui' as ui;


import 'package:material_ui/material_ui.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final Map<String, BitmapDescriptor> _emojiMarkers = {};

  @override
  void initState() {
    super.initState();
    _loadEmojiMarkers();
  }

  bool _locationLoading = false;
  bool _locationEnabled = false;

  String? _selectedLocation;

  // Tijdelijke coördinaten voor het fictieve festival.
  static const LatLng _festivalCenter = LatLng(
    51.4416,
    5.4697,
  );

  final List<_FestivalPlace> _places = [
    _FestivalPlace(
      name: 'Entree & Uitgang',
      icon: Icons.door_front_door,
      emoji: '🚪',
      color: const Color(0xFFFF5577),
      position: const LatLng(51.4419, 5.4695),
      description: 'Welkom op het festival!',
    ),
    _FestivalPlace(
      name: 'Food Truck Alley',
      icon: Icons.fastfood,
      emoji: '🍔',
      color: const Color(0xFFFFB347),
      position: const LatLng(51.4422, 5.4702),
      description: 'Ontdek lekker eten en drinken.',
    ),
    _FestivalPlace(
      name: 'Chill Space Disco',
      icon: Icons.nightlife,
      emoji: '🪩',
      color: const Color(0xFFBD70FF),
      position: const LatLng(51.4412, 5.4705),
      description: 'Ontspan en geniet van de muziek.',
    ),
    _FestivalPlace(
      name: 'Cosmic Stage 2',
      icon: Icons.music_note,
      emoji: '🎵',
      color: const Color(0xFF55B9FF),
      position: const LatLng(51.4426, 5.4688),
      description: 'Beleef de muziek bij Cosmic Stage.',
    ),
    _FestivalPlace(
      name: 'Neon Stage 3',
      icon: Icons.bolt,
      emoji: '⚡',
      color: const Color(0xFF50E6B0),
      position: const LatLng(51.4408, 5.4687),
      description: 'Dans mee bij Neon Stage.',
    ),
    _FestivalPlace(
      name: 'Main Stage (Galactic)',
      icon: Icons.graphic_eq,
      emoji: '🎤',
      color: const Color(0xFFFF65D5),
      position: const LatLng(51.4417, 5.4682),
      description: 'Het hoofdpodium van het festival!',
    ),
    _FestivalPlace(
      name: 'Toiletten & Bars',
      icon: Icons.local_bar,
      emoji: '🚻',
      color: const Color(0xFF55E5E5),
      position: const LatLng(51.4409, 5.4700),
      description: 'Vind toiletten en bars.',
    ),
  ];

  Set<Marker> get _markers {
    return _places.map((place) {
      return Marker(
        markerId: MarkerId(place.name),
        position: place.position,
        icon: _emojiMarkers[place.name] ?? BitmapDescriptor.defaultMarker,
        anchor: const Offset(0.5, 0.5),
        consumeTapEvents: true,
        infoWindow: InfoWindow(
          title: place.name,
          snippet: place.description,
        ),
        onTap: () {
          _goToPlace(place);
        },
      );
    }).toSet();
  }

  Future<void> _loadEmojiMarkers() async {
    final icons = <String, BitmapDescriptor>{};
    try {
      for (final place in _places) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        const center = Offset(72, 72);
        canvas.drawCircle(center, 64, Paint()
          ..color = place.color.withValues(alpha: 0.12));
        canvas.drawCircle(center, 57, Paint()
          ..color = place.color.withValues(alpha: 0.25));
        canvas.drawCircle(center, 51, Paint()
          ..color = const Color(0xFF21152F));
        canvas.drawCircle(center, 51, Paint()
          ..color = place.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5);
        final painter = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(place.icon.codePoint),
            style: TextStyle(
              fontSize: 72,
              fontFamily: place.icon.fontFamily,
              package: place.icon.fontPackage,
              color: place.color,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
        painter.dispose();
        final picture = recorder.endRecording();
        final image = await picture.toImage(144, 144);
        picture.dispose();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        if (bytes != null) {
          icons[place.name] = BitmapDescriptor.bytes(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
            width: 48,
            height: 48,
          );
        }
      }
      if (!mounted) return;
      setState(() => _emojiMarkers.addAll(icons));
    } catch (error) {
      debugPrint('Emoji markers laden mislukt: $error');
    }
  }

  Future<void> _goToPlace(_FestivalPlace place) async {
    setState(() {
      _selectedLocation = place.name;
    });

    await _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: place.position,
          zoom: 18,
          tilt: 35,
        ),
      ),
    );
  }

  Future<void> _goToMyLocation() async {
    if (_locationLoading) return;

    setState(() {
      _locationLoading = true;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        _showMessage(
          'Zet de locatievoorzieningen van je telefoon aan.',
        );
        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _showMessage(
          'Je hebt geen toestemming gegeven voor GPS.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _showMessage(
          'Geef locatietoegang via Instellingen.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        _locationEnabled = true;
        _selectedLocation = null;
      });

      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              position.latitude,
              position.longitude,
            ),
            zoom: 17,
          ),
        ),
      );
    } catch (e) {
      _showMessage('Locatie ophalen is niet gelukt.');
    } finally {
      if (mounted) {
        setState(() {
          _locationLoading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF342044),
      ),
    );
  }

  void _showFestivalOverview() {
    setState(() {
      _selectedLocation = null;
    });

    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        const CameraPosition(
          target: _festivalCenter,
          zoom: 16,
          tilt: 20,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedPlace = _places.where(
      (place) => place.name == _selectedLocation,
    );

    return Scaffold(
      backgroundColor: const Color(0xFF100B20),
      body: SafeArea(
        child: Stack(
          children: [
            // GOOGLE MAPS
            GoogleMap(
              style: _darkMapStyle,
              initialCameraPosition: const CameraPosition(
                target: _festivalCenter,
                zoom: 16,
                tilt: 20,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
              },
              markers: _markers,
              myLocationEnabled: _locationEnabled,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              compassEnabled: false,
              mapToolbarEnabled: false,
              buildingsEnabled: true,
              onTap: (_) {
                setState(() {
                  _selectedLocation = null;
                });
              },
            ),

            // TOP HEADER
            Positioned(
              top: 14,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xEE171025),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFF9B55DB)
                        .withValues(alpha: 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple
                          .withValues(alpha: 0.2),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: Color(0xFFFF65D5),
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FESTIVAL MAP',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Explore the Galactic Festival',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.location_on,
                      color: Color(0xFFFF65D5),
                    ),
                  ],
                ),
              ),
            ),

            // MY LOCATION BUTTON
            Positioned(
              right: 16,
              top: 115,
              child: _MapButton(
                icon: _locationLoading
                    ? Icons.hourglass_top
                    : Icons.my_location,
                tooltip: 'Mijn locatie',
                onTap: _goToMyLocation,
              ),
            ),

            // FESTIVAL OVERVIEW BUTTON
            Positioned(
              right: 16,
              top: 172,
              child: _MapButton(
                icon: Icons.map_outlined,
                tooltip: 'Festivaloverzicht',
                onTap: _showFestivalOverview,
              ),
            ),

            // SELECTED LOCATION CARD
            if (selectedPlace.isNotEmpty)
              Positioned(
                left: 16,
                right: 16,
                bottom: 180,
                child: _LocationCard(
                  place: selectedPlace.first,
                  onNavigate: () {
                    _goToPlace(selectedPlace.first);
                  },
                  onClose: () {
                    setState(() {
                      _selectedLocation = null;
                    });
                  },
                ),
              ),

            // BOTTOM LOCATION MENU
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.only(
                  top: 16,
                  bottom: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xF2171025),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(26),
                  ),
                  border: Border.all(
                    color: const Color(0xFF9B55DB)
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                      ),
                      child: Text(
                        'DISCOVER THE FESTIVAL',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                      ),
                      child: Text(
                        'Choose your destination',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                        ),
                        scrollDirection: Axis.horizontal,
                        itemCount: _places.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final place = _places[index];
                          final selected =
                              _selectedLocation == place.name;

                          return GestureDetector(
                            onTap: () => _goToPlace(place),
                            child: AnimatedContainer(
                              duration: const Duration(
                                milliseconds: 200,
                              ),
                              width: 100,
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: selected
                                    ? place.color.withValues(
                                        alpha: 0.2,
                                      )
                                    : const Color(0xFF261B36),
                                borderRadius:
                                    BorderRadius.circular(16),
                                border: Border.all(
                                  color: selected
                                      ? place.color
                                      : Colors.white12,
                                  width: selected ? 1.8 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    place.icon,
                                    color: place.color,
                                    size: 26,
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    place.name,
                                    textAlign: TextAlign.center,
                                    maxLines: 3,
                                    overflow:
                                        TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// FESTIVAL LOCATION MODEL
class _FestivalPlace {
  final String name;
  final String emoji;
  final IconData icon;
  final Color color;
  final LatLng position;
  final String description;

  const _FestivalPlace({
    required this.name,
    required this.emoji,
    required this.icon,
    required this.color,
    required this.position,
    required this.description,
  });
}

// ROUND MAP BUTTON
class _MapButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _MapButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFF21152F),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFBD70FF),
              ),
            ),
            child: Icon(
              icon,
              color: const Color(0xFFFF65D5),
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

// LOCATION INFORMATION CARD
class _LocationCard extends StatelessWidget {
  final _FestivalPlace place;
  final VoidCallback onNavigate;
  final VoidCallback onClose;

  const _LocationCard({
    required this.place,
    required this.onNavigate,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xF21B1229),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: place.color.withValues(alpha: 0.8),
        ),
      ),
      child: Row(
        children: [
          Icon(
            place.icon,
            color: place.color,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  place.description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Zoom naar locatie',
            onPressed: onNavigate,
            icon: Icon(
              Icons.near_me,
              color: place.color,
            ),
          ),
          IconButton(
            tooltip: 'Sluiten',
            onPressed: onClose,
            icon: const Icon(
              Icons.close,
              color: Colors.white70,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

// DARK GOOGLE MAP STYLE
const String _darkMapStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [{"color": "#171525"}]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [{"color": "#a89bbd"}]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [{"color": "#171525"}]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [{"color": "#392b50"}]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [{"color": "#100d20"}]
  },
  {
    "featureType": "poi",
    "elementType": "geometry",
    "stylers": [{"color": "#29203b"}]
  }
]
''';





import 'package:flutter/material.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({
    super.key,
    this.onTabSelected,
  });

  final ValueChanged<int>? onTabSelected;

  static const Color blue = Color(0xFF168FE0);

  void showLocations(BuildContext context) {
    final locations = [
      'Main Stage',
      'Stage 2',
      'Stage 3',
      'Food Court',
      'Toiletten',
      'EHBO',
      'Bar',
      'Ingang',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF171717),
      builder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Kies een locatie',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            ...locations.map(
              (location) => ListTile(
                leading: const Icon(
                  Icons.location_on,
                  color: blue,
                ),
                title: Text(
                  location,
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white54,
                  size: 16,
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LocationScreen(
                        location: location,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Festivalmap'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Container(
                      color: Colors.green.shade100,
                    ),
                    Positioned(
                      left: 20,
                      top: 20,
                      child: Text(
                        'FESTIVAL TERREIN',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade900,
                        ),
                      ),
                    ),
                    ...places.map((place) {
                      return Positioned(
                        left: constraints.maxWidth * place['x'] - 35,
                        top: constraints.maxHeight * place['y'] - 25,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedPlace = place['name'];
                            });
                          },
                          child: Column(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.deepPurple,
                                radius: 25,
                                child: Icon(
                                  place['icon'],
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.all(4),
                                color: Colors.white,
                                child: Text(
                                  place['name'],
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.deepPurple.shade50,
            child: Text(
              selectedPlace,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
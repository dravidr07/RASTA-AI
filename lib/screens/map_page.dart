
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController mapController = MapController();

  // Demo centre: Poonthandalam village, Kundrathur block.
  LatLng currentLocation = const LatLng(12.96424, 80.04976);

  String locationStatus = 'Demo location';
  bool locating = false;

  final List<Map<String, dynamic>> potholes = [
    {
      'name': 'Main Road',
      'severity': 'High',
      'location': const LatLng(12.9650, 80.0505),
      'color': Colors.red,
    },
    {
      'name': 'School Road',
      'severity': 'Medium',
      'location': const LatLng(12.9638, 80.0489),
      'color': Colors.orange,
    },
    {
      'name': 'Market Road',
      'severity': 'Low',
      'location': const LatLng(12.9632, 80.0510),
      'color': Colors.green,
    },
  ];

  Future<void> getCurrentLocation() async {
    if (locating) return;

    setState(() {
      locating = true;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Please enable GPS/location services.');
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission unavailable.');
      }

      final Position position =
          await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      final newLocation = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        currentLocation = newLocation;
        locationStatus =
            'Current GPS location (accuracy: '
            '${position.accuracy.toStringAsFixed(1)} m)';
      });

      mapController.move(newLocation, 16);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        locationStatus = 'GPS unavailable: $e';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          locating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RASTA AI - Road Map'),
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: locating ? null : getCurrentLocation,
            icon: const Icon(Icons.my_location),
            tooltip: 'Get my location',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on,
                  color: Colors.green,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(locationStatus)),
                if (locating)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: currentLocation,
                initialZoom: 15,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.rasta.ai',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: currentLocation,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 35,
                      ),
                    ),
                    ...potholes.map((pothole) {
                      return Marker(
                        point: pothole['location'] as LatLng,
                        width: 150,
                        height: 65,
                        child: GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(pothole['name']),
                                content: Text(
                                  'Severity: ${pothole['severity']}\n'
                                  'Demo pothole location',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context),
                                    child: const Text('Close'),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: pothole['color'] as Color,
                                size: 35,
                              ),
                              Text(
                                pothole['severity'] as String,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  backgroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                SimpleAttributionLayer(
                  builder: (context) {
                    return const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                        '© OpenStreetMap contributors',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black87,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

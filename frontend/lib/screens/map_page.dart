import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../models/rasta_data_models.dart';
import '../services/rasta_storage_service.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController mapController = MapController();
  final RastaStorageService _storage = RastaStorageService();

  LatLng currentLocation = const LatLng(12.96424, 80.04976);

  String locationStatus = 'Poonthandalam demo map centre';
  bool locating = false;
  bool hasGpsLocation = false;
  bool loadingReports = true;

  List<RoadReport> reports = [];
  Map<String, RoadDetection> detectionsById = {};

  @override
  void initState() {
    super.initState();
    loadRoadReports();
  }

  Future<void> loadRoadReports() async {
    if (mounted) {
      setState(() {
        loadingReports = true;
      });
    }

    try {
      final loadedReports = await _storage.getReports();
      final loadedDetections = await _storage.getDetections();

      final detectionMap = {
        for (final detection in loadedDetections) detection.id: detection,
      };

      if (!mounted) return;

      setState(() {
        reports = loadedReports;
        detectionsById = detectionMap;
        loadingReports = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingReports = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load road reports: $e')),
      );
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'in progress':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  Future<void> getCurrentLocation() async {
    if (locating) return;

    setState(() {
      locating = true;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Please enable GPS/location services.');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission unavailable.');
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      final newLocation = LatLng(position.latitude, position.longitude);

      setState(() {
        currentLocation = newLocation;
        hasGpsLocation = true;
        locationStatus =
            'GPS accuracy: ${position.accuracy.toStringAsFixed(1)} m';
      });

      mapController.move(newLocation, 16);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        locationStatus = 'GPS unavailable';
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Location error: $e')));
    } finally {
      if (mounted) {
        setState(() {
          locating = false;
        });
      }
    }
  }

  void showReportDetails(RoadReport report) {
    final detection = detectionsById[report.detectionId];
    final statusColor = getStatusColor(report.reviewStatus);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(report.roadName.isEmpty ? 'Road Report' : report.roadName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Potholes detected: ${detection?.potholeCount ?? 0}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text('Latitude: ${report.latitude.toStringAsFixed(6)}'),
              Text('Longitude: ${report.longitude.toStringAsFixed(6)}'),
              const SizedBox(height: 12),
              Text('Report ID: ${report.id}'),
              Text('Detection ID: ${report.detectionId}'),
              const SizedBox(height: 12),
              Text('Reported: ${report.reportedAt.toLocal()}'),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Status: '),
                  Text(
                    report.reviewStatus,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (detection == null)
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'Original detection details are unavailable.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = reports
        .where((r) => r.reviewStatus.toLowerCase() == 'pending')
        .length;

    final resolvedCount = reports
        .where((r) => r.reviewStatus.toLowerCase() == 'resolved')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RASTA AI - Road Map'),
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: loadRoadReports,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh road reports',
          ),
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
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(child: Text(locationStatus)),
                    if (locating)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Total Reports',
                        reports.length.toString(),
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Pending',
                        pendingCount.toString(),
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _summaryCard(
                        'Resolved',
                        resolvedCount.toString(),
                        Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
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
                        if (hasGpsLocation)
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
                        ...reports.map((report) {
                          final markerColor = getStatusColor(
                            report.reviewStatus,
                          );

                          final detection = detectionsById[report.detectionId];

                          return Marker(
                            point: LatLng(report.latitude, report.longitude),
                            width: 150,
                            height: 75,
                            child: GestureDetector(
                              onTap: () => showReportDetails(report),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: markerColor,
                                    size: 35,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      '${detection?.potholeCount ?? 0} potholes',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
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
                if (reports.isEmpty && !loadingReports)
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'No saved GPS road reports yet. '
                                'Run AI Detection and save a GPS report.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (loadingReports)
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

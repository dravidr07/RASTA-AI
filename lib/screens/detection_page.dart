
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/rasta_data_models.dart';
import '../services/rasta_storage_service.dart';
import '../services/rasta_location_service.dart';
import '../services/rasta_ai_service.dart';

class DetectionPage extends StatefulWidget {
  const DetectionPage({super.key});

  @override
  State<DetectionPage> createState() => _DetectionPageState();
}

class _DetectionPageState extends State<DetectionPage> {
  final RastaStorageService _storage = RastaStorageService();
  final RastaLocationService _locationService = RastaLocationService();
  final RastaAiService _aiService = RastaAiService();

  Uint8List? imageBytes;
  String? selectedFileName;

  bool analyzed = false;
  bool loading = false;
  bool locating = false;
  bool reportSaved = false;

  double? latitude;
  double? longitude;
  double? locationAccuracy;

  String? latestDetectionId;
  RoadDetection? latestResult;

  List<RoadDetection> savedDetections = [];

  @override
  void initState() {
    super.initState();
    _loadDetectionHistory();
  }

  Future<void> _loadDetectionHistory() async {
    try {
      final records = await _storage.getDetections();

      if (!mounted) return;

      setState(() {
        savedDetections = records.reversed.toList();
      });
    } catch (e) {
      debugPrint('Could not load detection history: $e');
    }
  }

  Future<void> selectImage() async {
    try {
      final picker = ImagePicker();

      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
      );

      if (file != null) {
        final bytes = await file.readAsBytes();

        if (!mounted) return;

        setState(() {
          imageBytes = bytes;
          selectedFileName = file.name;
          analyzed = false;
          reportSaved = false;
          latestDetectionId = null;
          latestResult = null;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image selection failed: $e')),
      );
    }
  }

  Future<void> captureLocation() async {
    if (locating) return;

    setState(() {
      locating = true;
    });

    try {
      final position = await _locationService.getCurrentLocation();

      if (!mounted) return;

      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
        locationAccuracy = position.accuracy;
        reportSaved = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GPS location captured successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('GPS error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          locating = false;
        });
      }
    }
  }

  Future<void> runAiAnalysis() async {
    if (imageBytes == null || loading) return;

    setState(() {
      loading = true;
      analyzed = false;
      latestDetectionId = null;
      latestResult = null;
      reportSaved = false;
    });

    try {
      // Send the selected image to the real FastAPI ONNX model.
      final response = await _aiService.detectPotholes(
        imageBytes: imageBytes!,
        fileName: selectedFileName ?? 'road.jpg',
      );

      final rawDetections = response['detections'] as List? ?? [];

      final detections = rawDetections.map((item) {
        return PotholeDetection.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();

      final now = DateTime.now();

      final record = RoadDetection(
        id: now.microsecondsSinceEpoch.toString(),
        imagePath: selectedFileName ?? 'road_image',
        imageWidth: (response['image_width'] as num?)?.toInt() ?? 0,
        imageHeight: (response['image_height'] as num?)?.toInt() ?? 0,
        potholeCount: (response['pothole_count'] as num?)?.toInt()
            ?? detections.length,
        detections: detections,
        modelName: 'best.onnx (ONNX Runtime)',
        inferenceMode: 'online',
        createdAt: now,
      );

      await _storage.saveDetection(record);
      await _loadDetectionHistory();

      if (!mounted) return;

      setState(() {
        analyzed = true;
        latestDetectionId = record.id;
        latestResult = record;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'AI analysis complete: ${record.potholeCount} potholes detected.',
          ),
          backgroundColor: const Color(0xFF176B45),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('AI detection failed: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 8),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> saveRoadReport() async {
    if (latestDetectionId == null ||
        latitude == null ||
        longitude == null) {
      return;
    }

    try {
      final now = DateTime.now();

      final report = RoadReport(
        id: now.microsecondsSinceEpoch.toString(),
        detectionId: latestDetectionId!,
        latitude: latitude!,
        longitude: longitude!,
        roadName: 'Not specified',
        reportedAt: now,
        reviewStatus: 'pending',
      );

      await _storage.saveReport(report);

      if (!mounted) return;

      setState(() {
        reportSaved = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Road report saved locally.'),
          backgroundColor: Color(0xFF176B45),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save road report: $e')),
      );
    }
  }

  Future<void> _deleteRecord(String id) async {
    try {
      await _storage.deleteDetection(id);
      await _loadDetectionHistory();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record deleted.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  double? get averageConfidence {
    final detections = latestResult?.detections ?? [];

    if (detections.isEmpty) return null;

    final total = detections.fold<double>(
      0,
      (sum, item) => sum + item.confidence,
    );

    return total / detections.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'RASTA AI - Pothole Detection',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Pothole Detection',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload a road image to detect potholes using the RASTA AI model.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 24),

            // Image preview
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 250),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: imageBytes == null
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo,
                          size: 65,
                          color: Color(0xFF176B45),
                        ),
                        SizedBox(height: 12),
                        Text('No road image selected'),
                        SizedBox(height: 6),
                        Text(
                          'Select an image from your computer',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.memory(
                        imageBytes!,
                        height: 320,
                        width: double.infinity,
                        fit: BoxFit.contain,
                      ),
                    ),
            ),

            if (selectedFileName != null) ...[
              const SizedBox(height: 8),
              Text(
                'Selected: $selectedFileName',
                style: const TextStyle(color: Colors.black54),
              ),
            ],

            const SizedBox(height: 20),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: loading ? null : selectImage,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload Road Image'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF176B45),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: imageBytes == null || loading
                      ? null
                      : runAiAnalysis,
                  icon: const Icon(Icons.analytics),
                  label: const Text('Detect Potholes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF176B45),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // GPS section
            const Text(
              'Road Location (GPS)',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Capture the actual device location for the road report.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 14),

            ElevatedButton.icon(
              onPressed: locating ? null : captureLocation,
              icon: const Icon(Icons.my_location),
              label: Text(
                locating ? 'Capturing GPS...' : 'Capture GPS Location',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF176B45),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
            ),

            if (locating) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],

            if (latitude != null && longitude != null) ...[
              const SizedBox(height: 14),
              Card(
                color: const Color(0xFFE8F3EB),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Color(0xFF176B45),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'GPS Location Captured',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Latitude: $latitude'),
                      const SizedBox(height: 6),
                      Text('Longitude: $longitude'),
                      const SizedBox(height: 6),
                      Text(
                        'Accuracy: ${locationAccuracy?.toStringAsFixed(1)} metres',
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            if (analyzed && latitude != null)
              ElevatedButton.icon(
                onPressed: reportSaved ? null : saveRoadReport,
                icon: const Icon(Icons.save),
                label: Text(
                  reportSaved
                      ? 'Road Report Saved'
                      : 'Save GPS Road Report',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF176B45),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),

            if (loading) ...[
              const SizedBox(height: 20),
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Running RASTA AI ONNX model...'),
                    SizedBox(height: 6),
                    Text(
                      'Please wait while the image is analysed.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ],

            // Actual AI results
            if (analyzed && latestResult != null) ...[
              const SizedBox(height: 20),
              Card(
                color: const Color(0xFFE8F3EB),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RASTA AI Detection Result',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Potholes detected: ${latestResult!.potholeCount}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        averageConfidence == null
                            ? 'Confidence: No detections'
                            : 'Average confidence: ${(averageConfidence! * 100).toStringAsFixed(1)}%',
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Image size: ${latestResult!.imageWidth} × ${latestResult!.imageHeight}',
                      ),
                      const SizedBox(height: 10),
                      Text('AI model: ${latestResult!.modelName}'),
                      const SizedBox(height: 10),
                      const Text(
                        'Inference: ONNX Runtime',
                        style: TextStyle(
                          color: Color(0xFF176B45),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (latestResult!.detections.isNotEmpty) ...[
                        const Divider(height: 28),
                        const Text(
                          'Individual detections',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ...latestResult!.detections.asMap().entries.map(
                          (entry) {
                            final detection = entry.value;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Text(
                                'Pothole ${entry.key + 1}: '
                                '${(detection.confidence * 100).toStringAsFixed(1)}% confidence',
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Saved detection history
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Saved Detection History',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh history',
                  onPressed: _loadDetectionHistory,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),

            Text(
              'Total saved records: ${savedDetections.length}',
              style: const TextStyle(
                color: Color(0xFF176B45),
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (savedDetections.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: Text('No detection records saved yet.'),
                  ),
                ),
              )
            else
              ...savedDetections.map(
                (record) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE8F3EB),
                      child: Icon(
                        Icons.car_crash,
                        color: Color(0xFF176B45),
                      ),
                    ),
                    title: Text(
                      'Potholes: ${record.potholeCount}',
                    ),
                    subtitle: Text(
                      'Mode: ${record.inferenceMode.toUpperCase()}\n'
                      'Model: ${record.modelName}\n'
                      'Saved: ${record.createdAt.toLocal()}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: 'Delete record',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      onPressed: () => _deleteRecord(record.id),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

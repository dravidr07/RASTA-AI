

class PotholeDetection {
  final String className;
  final double confidence;
  final List<double> boundingBox;

  const PotholeDetection({
    required this.className,
    required this.confidence,
    required this.boundingBox,
  });

  factory PotholeDetection.fromJson(Map<String, dynamic> json) {
    return PotholeDetection(
      className: json['class'] ?? 'pothole',
      confidence: (json['confidence'] as num).toDouble(),
      boundingBox: (json['bounding_box'] as List)
          .map((value) => (value as num).toDouble())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'class': className,
      'confidence': confidence,
      'bounding_box': boundingBox,
    };
  }
}

class RoadDetection {
  final String id;
  final String imagePath;
  final int imageWidth;
  final int imageHeight;
  final int potholeCount;
  final List<PotholeDetection> detections;
  final String modelName;
  final String inferenceMode;
  final DateTime createdAt;

  const RoadDetection({
    required this.id,
    required this.imagePath,
    required this.imageWidth,
    required this.imageHeight,
    required this.potholeCount,
    required this.detections,
    required this.modelName,
    required this.inferenceMode,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_path': imagePath,
      'image_width': imageWidth,
      'image_height': imageHeight,
      'pothole_count': potholeCount,
      'detections': detections.map((e) => e.toJson()).toList(),
      'model_name': modelName,
      'inference_mode': inferenceMode,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory RoadDetection.fromJson(Map<String, dynamic> json) {
    return RoadDetection(
      id: json['id'] as String,
      imagePath: json['image_path'] ?? '',
      imageWidth: json['image_width'] ?? 0,
      imageHeight: json['image_height'] ?? 0,
      potholeCount: json['pothole_count'] ?? 0,
      detections: (json['detections'] as List? ?? [])
          .map((e) => PotholeDetection.fromJson(
              Map<String, dynamic>.from(e)))
          .toList(),
      modelName: json['model_name'] ?? '',
      inferenceMode: json['inference_mode'] ?? 'online',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class RoadReport {
  final String id;
  final String detectionId;
  final double latitude;
  final double longitude;
  final String roadName;
  final DateTime reportedAt;
  final String reviewStatus;

  const RoadReport({
    required this.id,
    required this.detectionId,
    required this.latitude,
    required this.longitude,
    required this.roadName,
    required this.reportedAt,
    this.reviewStatus = 'pending',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'detection_id': detectionId,
      'latitude': latitude,
      'longitude': longitude,
      'road_name': roadName,
      'reported_at': reportedAt.toIso8601String(),
      'review_status': reviewStatus,
    };
  }

  factory RoadReport.fromJson(Map<String, dynamic> json) {
    return RoadReport(
      id: json['id'] as String,
      detectionId: json['detection_id'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      roadName: json['road_name'] ?? 'Unknown road',
      reportedAt: DateTime.parse(json['reported_at'] as String),
      reviewStatus: json['review_status'] ?? 'pending',
    );
  }
}

class Complaint {
  final String id;
  final String reportId;
  final String description;
  final String status;
  final DateTime createdAt;

  const Complaint({
    required this.id,
    required this.reportId,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_id': reportId,
      'description': description,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] as String,
      reportId: json['report_id'] as String,
      description: json['description'] ?? '',
      status: json['status'] ?? 'submitted',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class ContractorMatch {
  final String? contractorName;
  final String? tenderId;
  final String matchStatus;
  final String? evidenceSource;

  const ContractorMatch({
    this.contractorName,
    this.tenderId,
    required this.matchStatus,
    this.evidenceSource,
  });

  Map<String, dynamic> toJson() {
    return {
      'contractor_name': contractorName,
      'tender_id': tenderId,
      'match_status': matchStatus,
      'evidence_source': evidenceSource,
    };
  }

  factory ContractorMatch.fromJson(Map<String, dynamic> json) {
    return ContractorMatch(
      contractorName: json['contractor_name'],
      tenderId: json['tender_id'],
      matchStatus: json['match_status'] ?? 'not_verified',
      evidenceSource: json['evidence_source'],
    );
  }
}

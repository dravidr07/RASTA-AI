
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/rasta_data_models.dart';

class RastaStorageService {
  static const String _detectionsKey = 'rasta_detections';
  static const String _reportsKey = 'rasta_reports';
  static const String _complaintsKey = 'rasta_complaints';

  Future<void> _saveRecord(
    String key,
    Map<String, dynamic> record,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final records = prefs.getStringList(key) ?? [];

    final updatedRecords = records.where((item) {
      final decoded = jsonDecode(item) as Map<String, dynamic>;
      return decoded['id'] != record['id'];
    }).toList();

    updatedRecords.add(jsonEncode(record));

    await prefs.setStringList(key, updatedRecords);
  }

  Future<List<Map<String, dynamic>>> _getRecords(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(key) ?? [];

    return records.map((item) {
      return jsonDecode(item) as Map<String, dynamic>;
    }).toList();
  }

  Future<void> _deleteRecord(String key, String id) async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(key) ?? [];

    final updatedRecords = records.where((item) {
      final decoded = jsonDecode(item) as Map<String, dynamic>;
      return decoded['id'] != id;
    }).toList();

    await prefs.setStringList(key, updatedRecords);
  }

  // Detection storage
  Future<void> saveDetection(RoadDetection detection) async {
    await _saveRecord(_detectionsKey, detection.toJson());
  }

  Future<List<RoadDetection>> getDetections() async {
    final records = await _getRecords(_detectionsKey);

    return records.map((item) {
      return RoadDetection.fromJson(item);
    }).toList();
  }

  Future<void> deleteDetection(String id) async {
    await _deleteRecord(_detectionsKey, id);
  }

  // Road report storage
  Future<void> saveReport(RoadReport report) async {
    await _saveRecord(_reportsKey, report.toJson());
  }

  Future<List<RoadReport>> getReports() async {
    final records = await _getRecords(_reportsKey);

    return records.map((item) {
      return RoadReport.fromJson(item);
    }).toList();
  }

  Future<void> deleteReport(String id) async {
    await _deleteRecord(_reportsKey, id);
  }

  // Complaint storage
  Future<void> saveComplaint(Complaint complaint) async {
    await _saveRecord(_complaintsKey, complaint.toJson());
  }

  Future<List<Complaint>> getComplaints() async {
    final records = await _getRecords(_complaintsKey);

    return records.map((item) {
      return Complaint.fromJson(item);
    }).toList();
  }

  Future<void> deleteComplaint(String id) async {
    await _deleteRecord(_complaintsKey, id);
  }

  // Storage summary
  Future<Map<String, int>> getStorageSummary() async {
    final detections = await getDetections();
    final reports = await getReports();
    final complaints = await getComplaints();

    return {
      'detections': detections.length,
      'reports': reports.length,
      'complaints': complaints.length,
    };
  }

  // Use only when intentionally clearing all local project data.
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_detectionsKey);
    await prefs.remove(_reportsKey);
    await prefs.remove(_complaintsKey);
  }
}

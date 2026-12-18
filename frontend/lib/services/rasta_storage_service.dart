import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/rasta_data_models.dart';

class RastaStorageService {
  static const String _detectionsKey = 'rasta_detections';
  static const String _reportsKey = 'rasta_reports';
  static const String _complaintsKey = 'rasta_complaints';
  static const String _contractorsKey = 'rasta_contractors';

  Future<void> _saveRecord(String key, Map<String, dynamic> record) async {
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
    return records.map((item) => RoadDetection.fromJson(item)).toList();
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
    return records.map((item) => RoadReport.fromJson(item)).toList();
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
    return records.map((item) => Complaint.fromJson(item)).toList();
  }

  Future<void> deleteComplaint(String id) async {
    await _deleteRecord(_complaintsKey, id);
  }

  // Contractor accountability storage
  Future<void> saveContractorRecord(Map<String, dynamic> record) async {
    if (record['id'] == null || record['id'].toString().isEmpty) {
      throw ArgumentError('Contractor record must have an id.');
    }

    await _saveRecord(_contractorsKey, record);
  }

  Future<List<Map<String, dynamic>>> getContractorRecords() async {
    return _getRecords(_contractorsKey);
  }

  Future<void> deleteContractorRecord(String id) async {
    await _deleteRecord(_contractorsKey, id);
  }

  // Storage summary
  Future<Map<String, int>> getStorageSummary() async {
    final detections = await getDetections();
    final reports = await getReports();
    final complaints = await getComplaints();
    final contractors = await getContractorRecords();

    return {
      'detections': detections.length,
      'reports': reports.length,
      'complaints': complaints.length,
      'contractors': contractors.length,
    };
  }

  // Use only when intentionally clearing all local project data.
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_detectionsKey);
    await prefs.remove(_reportsKey);
    await prefs.remove(_complaintsKey);
    await prefs.remove(_contractorsKey);
  }
}

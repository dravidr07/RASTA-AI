import 'package:flutter/material.dart';

import '../models/rasta_data_models.dart';
import '../services/rasta_storage_service.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  final RastaStorageService _storage = RastaStorageService();

  late Future<_AnalyticsData> _analyticsFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _analyticsFuture = _loadAnalytics();
    });
  }

  Future<_AnalyticsData> _loadAnalytics() async {
    final results = await Future.wait([
      _storage.getDetections(),
      _storage.getReports(),
      _storage.getComplaints(),
    ]);

    final detections = results[0] as List<RoadDetection>;
    final reports = results[1] as List<RoadReport>;
    final complaints = results[2] as List<Complaint>;

    final totalPotholes = detections.fold<int>(
      0,
      (sum, item) => sum + item.potholeCount,
    );

    final resolved = complaints.where((item) {
      final status = item.status.toLowerCase();
      return status.contains('resolved') ||
          status.contains('completed') ||
          status.contains('closed');
    }).length;

    final inProgress = complaints.where((item) {
      final status = item.status.toLowerCase();
      return status.contains('progress') || status.contains('working');
    }).length;

    final pending = complaints.length - resolved - inProgress;

    final roadCounts = <String, int>{};

    for (final report in reports) {
      final road = report.roadName.trim().isEmpty
          ? 'Unknown Road'
          : report.roadName;

      roadCounts[road] = (roadCounts[road] ?? 0) + 1;
    }

    final sortedRoads = roadCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    detections.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return _AnalyticsData(
      detections: detections,
      reports: reports,
      complaints: complaints,
      totalPotholes: totalPotholes,
      resolved: resolved,
      inProgress: inProgress,
      pending: pending,
      roadCounts: sortedRoads,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RASTA AI - Analytics'),
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh analytics',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<_AnalyticsData>(
        future: _analyticsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text('Unable to load analytics'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Road Monitoring Analytics',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173D30),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Live summary of records saved on this device.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 18),

                _infoBanner(),

                const SizedBox(height: 24),
                _sectionTitle('Overview'),
                const SizedBox(height: 14),

                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _MetricCard(
                      title: 'Potholes Detected',
                      value: '${data.totalPotholes}',
                      icon: Icons.warning_amber,
                      color: Colors.orange,
                    ),
                    _MetricCard(
                      title: 'Detection Sessions',
                      value: '${data.detections.length}',
                      icon: Icons.camera_alt,
                      color: Colors.blue,
                    ),
                    _MetricCard(
                      title: 'Road Reports',
                      value: '${data.reports.length}',
                      icon: Icons.route,
                      color: Colors.purple,
                    ),
                    _MetricCard(
                      title: 'Complaints',
                      value: '${data.complaints.length}',
                      icon: Icons.assignment,
                      color: Colors.teal,
                    ),
                  ],
                ),

                const SizedBox(height: 28),
                _sectionTitle('Complaint Status'),
                const SizedBox(height: 14),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _StatusRow(
                          label: 'Pending',
                          count: data.pending,
                          color: Colors.orange,
                        ),
                        const Divider(),
                        _StatusRow(
                          label: 'In Progress',
                          count: data.inProgress,
                          color: Colors.blue,
                        ),
                        const Divider(),
                        _StatusRow(
                          label: 'Resolved',
                          count: data.resolved,
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),
                _sectionTitle('Road-wise Reports'),
                const SizedBox(height: 14),

                if (data.roadCounts.isEmpty)
                  _emptyCard('No road reports saved yet.')
                else
                  Card(
                    child: Column(
                      children: data.roadCounts.map((entry) {
                        return ListTile(
                          leading: const Icon(
                            Icons.location_on,
                            color: Color(0xFF176B45),
                          ),
                          title: Text(entry.key),
                          trailing: Text(
                            '${entry.value} reports',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                const SizedBox(height: 28),
                _sectionTitle('Recent AI Detections'),
                const SizedBox(height: 14),

                if (data.detections.isEmpty)
                  _emptyCard('No AI detections saved yet.')
                else
                  Card(
                    child: Column(
                      children: data.detections.take(10).map((item) {
                        return ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFE8CC),
                            child: Icon(
                              Icons.warning_amber,
                              color: Colors.deepOrange,
                            ),
                          ),
                          title: Text('${item.potholeCount} potholes detected'),
                          subtitle: Text(
                            '${_formatDate(item.createdAt)}'
                            ' • ${item.inferenceMode}',
                          ),
                          trailing: const Icon(
                            Icons.chevron_right,
                            color: Colors.grey,
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                const SizedBox(height: 28),
                _sectionTitle('How this helps the Panchayat'),
                const SizedBox(height: 10),

                const _BenefitTile(
                  icon: Icons.location_on,
                  text: 'Identify roads with more reported damage.',
                ),
                const _BenefitTile(
                  icon: Icons.assignment_turned_in,
                  text: 'Monitor complaint and repair progress.',
                ),
                const _BenefitTile(
                  icon: Icons.analytics,
                  text: 'Use saved detection records for planning.',
                ),

                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'RASTA AI • Local device analytics',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: const Row(
        children: [
          Icon(Icons.verified_outlined, color: Colors.green),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Numbers are calculated from records saved in this app. '
              'They are not government-wide statistics.',
              style: TextStyle(
                color: Color(0xFF245B3C),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
    );
  }

  Widget _emptyCard(String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Center(
          child: Text(message, style: const TextStyle(color: Colors.black54)),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');

    return '$day/$month/${local.year}';
  }
}

class _AnalyticsData {
  final List<RoadDetection> detections;
  final List<RoadReport> reports;
  final List<Complaint> complaints;
  final int totalPotholes;
  final int resolved;
  final int inProgress;
  final int pending;
  final List<MapEntry<String, int>> roadCounts;

  const _AnalyticsData({
    required this.detections,
    required this.reports,
    required this.complaints,
    required this.totalPotholes,
    required this.resolved,
    required this.inProgress,
    required this.pending,
    required this.roadCounts,
  });
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 12),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(title, style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatusRow({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(Icons.circle, color: color, size: 12),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          Text('$count', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _BenefitTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BenefitTile({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF176B45)),
      title: Text(text),
    );
  }
}

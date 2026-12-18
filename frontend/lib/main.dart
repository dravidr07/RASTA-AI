import 'package:flutter/material.dart';

import 'models/rasta_data_models.dart';
import 'screens/analytics_page.dart';
import 'screens/complaint_page.dart';
import 'screens/contractor_page.dart';
import 'screens/detection_page.dart';
import 'screens/map_page.dart';
import 'services/rasta_storage_service.dart';

void main() {
  runApp(const RastaAI());
}

class RastaAI extends StatelessWidget {
  const RastaAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RASTA AI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B45)),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final RastaStorageService _storage = RastaStorageService();

  late Future<_DashboardData> _dashboardFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _dashboardFuture = _loadDashboard();
    });
  }

  Future<_DashboardData> _loadDashboard() async {
    final results = await Future.wait([
      _storage.getDetections(),
      _storage.getReports(),
      _storage.getComplaints(),
    ]);

    final detections = results[0] as List<RoadDetection>;
    final reports = results[1] as List<RoadReport>;
    final complaints = results[2] as List<Complaint>;

    final potholes = detections.fold<int>(
      0,
      (total, detection) => total + detection.potholeCount,
    );

    final resolved = complaints.where((complaint) {
      final status = complaint.status.toLowerCase();
      return status.contains('resolved') ||
          status.contains('completed') ||
          status.contains('closed');
    }).length;

    detections.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return _DashboardData(
      potholes: potholes,
      detections: detections,
      reports: reports,
      complaints: complaints,
      resolved: resolved,
    );
  }

  void _openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    ).then((_) => _refresh());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: const Color(0xFF173D30),
            selectedIndex: 0,
            onDestinationSelected: (index) {
              if (index == 1) {
                _openPage(const DetectionPage());
              } else if (index == 2) {
                _openPage(const MapPage());
              } else if (index == 3) {
                _openPage(const ContractorPage());
              } else if (index == 4) {
                _openPage(const ComplaintPage());
              } else if (index == 5) {
                _openPage(const AnalyticsPage());
              }
            },
            labelType: NavigationRailLabelType.all,
            selectedIconTheme: const IconThemeData(color: Colors.white),
            unselectedIconTheme: const IconThemeData(color: Colors.white70),
            selectedLabelTextStyle: const TextStyle(color: Colors.white),
            unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Icon(Icons.route, color: Colors.white, size: 38),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.dashboard),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.camera_alt),
                label: Text('Detection'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.map),
                label: Text('Road Map'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.engineering),
                label: Text('Contractors'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.report),
                label: Text('Complaints'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.analytics),
                label: Text('Analytics'),
              ),
            ],
          ),

          Expanded(
            child: FutureBuilder<_DashboardData>(
              future: _dashboardFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Unable to load dashboard data.'),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final data = snapshot.data!;

                return RefreshIndicator(
                  onRefresh: () async => _refresh(),
                  child: ListView(
                    padding: const EdgeInsets.all(28),
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'RASTA AI',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF173D30),
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  'AI-Powered Road Monitoring and Accountability',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Refresh dashboard',
                            onPressed: _refresh,
                            icon: const Icon(Icons.refresh),
                          ),
                          const CircleAvatar(
                            backgroundColor: Color(0xFFDDECE3),
                            child: Icon(Icons.person, color: Color(0xFF176B45)),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      const Text(
                        'Dashboard Overview',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Your saved road monitoring activity',
                        style: TextStyle(color: Colors.black54),
                      ),

                      const SizedBox(height: 18),

                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          StatCard(
                            title: 'Potholes Detected',
                            value: '${data.potholes}',
                            icon: Icons.warning_amber,
                            color: Colors.orange,
                          ),
                          StatCard(
                            title: 'Detection Sessions',
                            value: '${data.detections.length}',
                            icon: Icons.camera_alt,
                            color: Colors.blue,
                          ),
                          StatCard(
                            title: 'Road Reports',
                            value: '${data.reports.length}',
                            icon: Icons.route,
                            color: Colors.purple,
                          ),
                          StatCard(
                            title: 'Complaints Resolved',
                            value: '${data.resolved}/${data.complaints.length}',
                            icon: Icons.check_circle,
                            color: Colors.green,
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      const Text(
                        'Recent AI Detection Activity',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (data.detections.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                'No detections yet. Open Detection '
                                'to analyse your first road image.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      else
                        Card(
                          child: Column(
                            children: data.detections.take(5).map((detection) {
                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Color(0xFFFFE8CC),
                                  child: Icon(
                                    Icons.warning_amber,
                                    color: Colors.deepOrange,
                                  ),
                                ),
                                title: Text(
                                  '${detection.potholeCount} potholes detected',
                                ),
                                subtitle: Text(
                                  '${detection.createdAt.toLocal()}'
                                  '\n${detection.inferenceMode}',
                                ),
                                isThreeLine: true,
                              );
                            }).toList(),
                          ),
                        ),

                      const SizedBox(height: 24),

                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _ActionButton(
                            label: 'Detect Potholes',
                            icon: Icons.camera_alt,
                            onTap: () => _openPage(const DetectionPage()),
                          ),
                          _ActionButton(
                            label: 'View Road Map',
                            icon: Icons.map,
                            onTap: () => _openPage(const MapPage()),
                          ),
                          _ActionButton(
                            label: 'View Complaints',
                            icon: Icons.assignment,
                            onTap: () => _openPage(const ComplaintPage()),
                          ),
                          _ActionButton(
                            label: 'View Analytics',
                            icon: Icons.analytics,
                            onTap: () => _openPage(const AnalyticsPage()),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      const Center(
                        child: Text(
                          'RASTA AI • Data stored locally on this device',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardData {
  final int potholes;
  final List<RoadDetection> detections;
  final List<RoadReport> reports;
  final List<Complaint> complaints;
  final int resolved;

  const _DashboardData({
    required this.potholes,
    required this.detections,
    required this.reports,
    required this.complaints,
    required this.resolved,
  });
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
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
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 15),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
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

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        foregroundColor: const Color(0xFF176B45),
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
    );
  }
}

import 'screens/analytics_page.dart';
import 'screens/complaint_page.dart';

import 'screens/contractor_page.dart';
import 'screens/map_page.dart';
import 'package:flutter/material.dart';
import 'screens/detection_page.dart';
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B45),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DetectionPage(),
      ),
    );} else if (index == 2) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const MapPage(),
    ),
  );
} else if (index == 3) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ContractorPage(),
    ),
  );} else if (index == 4) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ComplaintPage(),
    ),
  );
} else if (index == 5) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const AnalyticsPage(),
    ),
  );
}
},            labelType: NavigationRailLabelType.all,
            selectedIconTheme:
                const IconThemeData(color: Colors.white),
            unselectedIconTheme:
                const IconThemeData(color: Colors.white70),
            selectedLabelTextStyle:
                const TextStyle(color: Colors.white),
            unselectedLabelTextStyle:
                const TextStyle(color: Colors.white70),
            leading: const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Icon(
                Icons.route,
                color: Colors.white,
                size: 38,
              ),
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
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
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
                      CircleAvatar(
                        backgroundColor: Color(0xFFDDECE3),
                        child: Icon(
                          Icons.person,
                          color: Color(0xFF176B45),
                        ),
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
                  const SizedBox(height: 18),
                  const Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      StatCard(
                        title: 'Potholes Detected',
                        value: '128',
                        icon: Icons.warning_amber,
                        color: Colors.orange,
                      ),
                      StatCard(
                        title: 'Roads Monitored',
                        value: '42',
                        icon: Icons.route,
                        color: Colors.blue,
                      ),
                      StatCard(
                        title: 'Complaints',
                        value: '36',
                        icon: Icons.assignment,
                        color: Colors.purple,
                      ),
                      StatCard(
                        title: 'Resolved',
                        value: '18',
                        icon: Icons.check_circle,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Recent Road Reports',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Card(
                      child: ListView(
                        children: const [
                          ReportTile(
                            id: 'RST001',
                            road: 'Main Road',
                            severity: 'High',
                            status: 'Detected',
                            color: Colors.red,
                          ),
                          Divider(height: 1),
                          ReportTile(
                            id: 'RST002',
                            road: 'School Road',
                            severity: 'Medium',
                            status: 'Submitted',
                            color: Colors.orange,
                          ),
                          Divider(height: 1),
                          ReportTile(
                            id: 'RST003',
                            road: 'Market Road',
                            severity: 'Low',
                            status: 'In Progress',
                            color: Colors.blue,
                          ),
                          Divider(height: 1),
                          ReportTile(
                            id: 'RST004',
                            road: 'Bus Stand Road',
                            severity: 'High',
                            status: 'Contractor Unverified',
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Prototype dashboard • Sample demonstration data',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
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
              Text(
                title,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReportTile extends StatelessWidget {
  final String id;
  final String road;
  final String severity;
  final String status;
  final Color color;

  const ReportTile({
    super.key,
    required this.id,
    required this.road,
    required this.severity,
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.warning_amber, color: color),
      title: Text('$id • $road'),
      subtitle: Text('Severity: $severity'),
      trailing: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

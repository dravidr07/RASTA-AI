
import 'package:flutter/material.dart';

class ComplaintPage extends StatefulWidget {
  const ComplaintPage({super.key});

  @override
  State<ComplaintPage> createState() => _ComplaintPageState();
}

class _ComplaintPageState extends State<ComplaintPage> {
  final List<Map<String, dynamic>> complaints = [
    {
      'id': 'RASTA-001',
      'road': 'Main Road',
      'description': 'Pothole reported near the bus stop.',
      'date': '17 Dec 2026',
      'status': 'Submitted',
    },
    {
      'id': 'RASTA-002',
      'road': 'School Road',
      'description': 'Damaged road surface near the school.',
      'date': '16 Dec 2026',
      'status': 'In Progress',
    },
    {
      'id': 'RASTA-003',
      'road': 'Market Road',
      'description': 'Road repair request.',
      'date': '15 Dec 2026',
      'status': 'Resolved',
    },
  ];

  Color statusColor(String status) {
    switch (status) {
      case 'Submitted':
        return Colors.orange;
      case 'In Progress':
        return Colors.blue;
      case 'Resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void showComplaintDetails(Map<String, dynamic> complaint) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(complaint['id']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Road: ${complaint['road']}'),
            const SizedBox(height: 10),
            Text('Description: ${complaint['description']}'),
            const SizedBox(height: 10),
            Text('Date: ${complaint['date']}'),
            const SizedBox(height: 10),
            Text('Status: ${complaint['status']}'),
            const SizedBox(height: 16),
            const Text(
              'Demo complaint record. Live authority tracking '
              'is not connected yet.',
              style: TextStyle(
                color: Colors.deepOrange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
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

  void createDemoComplaint() {
    setState(() {
      final number = complaints.length + 1;

      complaints.insert(0, {
        'id': 'RASTA-${number.toString().padLeft(3, '0')}',
        'road': 'New Road Report',
        'description': 'New complaint created for demonstration.',
        'date': '17 Dec 2026',
        'status': 'Submitted',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo complaint created successfully.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final submitted = complaints
        .where((item) => item['status'] == 'Submitted')
        .length;
    final inProgress = complaints
        .where((item) => item['status'] == 'In Progress')
        .length;
    final resolved = complaints
        .where((item) => item['status'] == 'Resolved')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RASTA AI - Complaints'),
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Complaint Management',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'View complaints and track road repair progress.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: const Text(
                'DEMO MODE: These are sample complaints. '
                'They are not submitted to a real government authority.',
                style: TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildCountCard(
                    'Submitted',
                    submitted,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildCountCard(
                    'In Progress',
                    inProgress,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildCountCard(
                    'Resolved',
                    resolved,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: createDemoComplaint,
                icon: const Icon(Icons.add),
                label: const Text('Create Demo Complaint'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF176B45),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Complaint History',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...complaints.map((complaint) {
              final status = complaint['status'] as String;

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.report_problem_outlined,
                            color: Color(0xFF176B45),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              complaint['id'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor(status).withAlpha(25),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: statusColor(status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        complaint['road'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(complaint['description']),
                      const SizedBox(height: 6),
                      Text(
                        'Date: ${complaint['date']}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              showComplaintDetails(complaint),
                          icon: const Icon(Icons.visibility),
                          label: const Text('Track Complaint'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCountCard(String title, int count, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 8,
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

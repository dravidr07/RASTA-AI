
import 'package:flutter/material.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RASTA AI - Analytics'),
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Road Monitoring Analytics',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Understand road damage and complaint performance.',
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
                'DEMO MODE: All statistics and charts below use sample '
                'data. They are not live government or AI measurements.',
                style: TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            const Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                _MetricCard(
                  title: 'Total Detections',
                  value: '128',
                  icon: Icons.warning_amber,
                  color: Colors.orange,
                ),
                _MetricCard(
                  title: 'High Priority',
                  value: '32',
                  icon: Icons.priority_high,
                  color: Colors.red,
                ),
                _MetricCard(
                  title: 'Complaints',
                  value: '36',
                  icon: Icons.assignment,
                  color: Colors.blue,
                ),
                _MetricCard(
                  title: 'Resolved',
                  value: '18',
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              'Road Damage Distribution',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            const _DamageBar(
              label: 'High',
              count: 32,
              total: 128,
              color: Colors.red,
            ),
            const _DamageBar(
              label: 'Medium',
              count: 56,
              total: 128,
              color: Colors.orange,
            ),
            const _DamageBar(
              label: 'Low',
              count: 40,
              total: 128,
              color: Colors.green,
            ),
            const SizedBox(height: 28),
            const Text(
              'Complaint Status',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _StatusRow(
                      label: 'Submitted',
                      count: 10,
                      color: Colors.orange,
                    ),
                    const Divider(),
                    _StatusRow(
                      label: 'In Progress',
                      count: 8,
                      color: Colors.blue,
                    ),
                    const Divider(),
                    _StatusRow(
                      label: 'Resolved',
                      count: 18,
                      color: Colors.green,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Road-wise Reports',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            const Card(
              child: Column(
                children: [
                  _RoadRow(
                    road: 'Main Road',
                    reports: '42',
                    priority: 'High',
                    color: Colors.red,
                  ),
                  Divider(height: 1),
                  _RoadRow(
                    road: 'School Road',
                    reports: '28',
                    priority: 'Medium',
                    color: Colors.orange,
                  ),
                  Divider(height: 1),
                  _RoadRow(
                    road: 'Market Road',
                    reports: '18',
                    priority: 'Low',
                    color: Colors.green,
                  ),
                  Divider(height: 1),
                  _RoadRow(
                    road: 'Bus Stand Road',
                    reports: '40',
                    priority: 'High',
                    color: Colors.red,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'How this helps the Panchayat',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const _BenefitTile(
              icon: Icons.location_on,
              text: 'Identify roads with more reported damage.',
            ),
            const _BenefitTile(
              icon: Icons.assignment_turned_in,
              text: 'Monitor complaint and repair progress.',
            ),
            const _BenefitTile(
              icon: Icons.account_balance,
              text: 'Support evidence-based maintenance planning.',
            ),
          ],
        ),
      ),
    );
  }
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

class _DamageBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const _DamageBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text('$count / $total'),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: count / total,
              minHeight: 13,
              color: color,
              backgroundColor: Colors.grey.shade200,
            ),
          ),
        ],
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
          Text(
            '$count',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _RoadRow extends StatelessWidget {
  final String road;
  final String reports;
  final String priority;
  final Color color;

  const _RoadRow({
    required this.road,
    required this.reports,
    required this.priority,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(road),
      subtitle: Text('$reports sample reports'),
      trailing: Text(
        priority,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _BenefitTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BenefitTile({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF176B45)),
      title: Text(text),
    );
  }
}

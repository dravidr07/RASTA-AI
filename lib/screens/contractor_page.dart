
import 'package:flutter/material.dart';

class ContractorPage extends StatefulWidget {
  const ContractorPage({super.key});

  @override
  State<ContractorPage> createState() => _ContractorPageState();
}

class _ContractorPageState extends State<ContractorPage> {
  final TextEditingController searchController =
      TextEditingController();

  final List<Map<String, dynamic>> contractors = [
    {
      'road': 'Main Road',
      'contractor': 'Sample Contractor A',
      'tender': 'DEMO-TN-001',
      'work': 'Road maintenance',
      'period': 'Sample: 2025–2026',
      'status': 'Demo record',
      'verified': false,
    },
    {
      'road': 'School Road',
      'contractor': 'Sample Contractor B',
      'tender': 'DEMO-TN-002',
      'work': 'Road repair',
      'period': 'Sample: 2025–2026',
      'status': 'Demo record',
      'verified': false,
    },
    {
      'road': 'Market Road',
      'contractor': 'Not available',
      'tender': 'Not available',
      'work': 'No matching record',
      'period': 'Not available',
      'status': 'Contractor Not Verified',
      'verified': false,
    },
  ];

  String searchText = '';

  List<Map<String, dynamic>> get filteredContractors {
    return contractors.where((item) {
      final query = searchText.toLowerCase();

      return item['road'].toString().toLowerCase().contains(query) ||
          item['contractor'].toString().toLowerCase().contains(query) ||
          item['tender'].toString().toLowerCase().contains(query);
    }).toList();
  }

  void showDetails(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item['road']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Contractor: ${item['contractor']}'),
            const SizedBox(height: 8),
            Text('Tender ID: ${item['tender']}'),
            const SizedBox(height: 8),
            Text('Work: ${item['work']}'),
            const SizedBox(height: 8),
            Text('Period: ${item['period']}'),
            const SizedBox(height: 8),
            Text('Status: ${item['status']}'),
            const SizedBox(height: 16),
            const Text(
              'This is sample demonstration data. '
              'No real government record has been verified.',
              style: TextStyle(
                color: Colors.deepOrange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final records = filteredContractors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RASTA AI - Contractors'),
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Contractor Identification',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Find road maintenance and tender information.',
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
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: Colors.deepOrange),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'DEMO MODE: These are sample records only. '
                      'Connect official tender and work-order records '
                      'before identifying real contractors.',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search road, contractor or tender ID',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Road Maintenance Records',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text('${records.length} records'),
              ],
            ),

            const SizedBox(height: 12),

            if (records.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Text('No matching records found.'),
                ),
              ),

            ...records.map((item) {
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
                            Icons.engineering,
                            color: Color(0xFF176B45),
                            size: 30,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item['road'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Contractor: ${item['contractor']}'),
                      const SizedBox(height: 6),
                      Text('Tender ID: ${item['tender']}'),
                      const SizedBox(height: 6),
                      Text('Work: ${item['work']}'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item['status'],
                              style: const TextStyle(
                                color: Colors.deepOrange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () => showDetails(item),
                          icon: const Icon(Icons.visibility),
                          label: const Text('View Details'),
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
}

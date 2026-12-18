import 'package:flutter/material.dart';

import '../services/rasta_storage_service.dart';
import '../services/rasta_tender_service.dart';

class ContractorPage extends StatefulWidget {
  const ContractorPage({super.key});

  @override
  State<ContractorPage> createState() => _ContractorPageState();
}

class _ContractorPageState extends State<ContractorPage> {
  final RastaStorageService storage = RastaStorageService();
  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> contractors = [];
  String searchText = '';
  bool isLoading = true;
  final RastaTenderService tenderService = RastaTenderService();
  List<Map<String, dynamic>> officialTenders = [];
  bool isLoadingTenders = true;
  String? tenderError;

  final List<Map<String, dynamic>> demoRecords = [
    {
      'id': 'contractor-001',
      'road': 'Main Road',
      'contractor': 'Sample Contractor A',
      'tender': 'DEMO-TN-001',
      'work': 'Road maintenance',
      'period': '2025-2026',
      'progress': 'In Progress',
      'evidence': 'Not Submitted',
      'remarks': 'Sample demonstration record',
    },
    {
      'id': 'contractor-002',
      'road': 'School Road',
      'contractor': 'Sample Contractor B',
      'tender': 'DEMO-TN-002',
      'work': 'Road repair',
      'period': '2025-2026',
      'progress': 'Completed',
      'evidence': 'Submitted - Demo',
      'remarks': 'Sample repair completion evidence',
    },
    {
      'id': 'contractor-003',
      'road': 'Market Road',
      'contractor': 'Not available',
      'tender': 'Not available',
      'work': 'No matching record',
      'period': 'Not available',
      'progress': 'Not Started',
      'evidence': 'Not Available',
      'remarks': 'Contractor details not available',
    },
  ];

  @override
  void initState() {
    super.initState();
    loadContractors();
    loadOfficialTenders();
  }

  Future<void> loadContractors() async {
    try {
      var records = await storage.getContractorRecords();

      if (records.isEmpty) {
        for (final item in demoRecords) {
          await storage.saveContractorRecord(item);
        }
        records = await storage.getContractorRecords();
      }

      if (!mounted) return;

      setState(() {
        contractors = records;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not load records: $e')));
    }
  }

  Future<void> loadOfficialTenders() async {
    try {
      final records = await tenderService.fetchTenders();

      if (!mounted) return;

      setState(() {
        officialTenders = records;
        tenderError = null;
        isLoadingTenders = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        tenderError = e.toString();
        isLoadingTenders = false;
      });
    }
  }

  List<Map<String, dynamic>> get filteredContractors {
    final query = searchText.toLowerCase();

    return contractors.where((item) {
      return item['road'].toString().toLowerCase().contains(query) ||
          item['contractor'].toString().toLowerCase().contains(query) ||
          item['tender'].toString().toLowerCase().contains(query);
    }).toList();
  }

  Color progressColor(String progress) {
    switch (progress) {
      case 'Completed':
        return Colors.green;
      case 'In Progress':
        return Colors.blue;
      case 'Needs Rework':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Future<void> updateRecord(Map<String, dynamic> item) async {
    String selectedProgress = item['progress'];
    String selectedEvidence = item['evidence'];

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Update Repair Record'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Repair Progress'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedProgress,
                      isExpanded: true,
                      items:
                          [
                            'Not Started',
                            'In Progress',
                            'Completed',
                            'Needs Rework',
                          ].map((value) {
                            return DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedProgress = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text('Evidence Status'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedEvidence,
                      isExpanded: true,
                      items:
                          [
                            'Not Submitted',
                            'Submitted - Demo',
                            'Reviewed - Demo',
                            'Not Available',
                          ].map((value) {
                            return DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedEvidence = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Demo mode: These changes are not official verification.',
                      style: TextStyle(color: Colors.deepOrange, fontSize: 12),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final updated = Map<String, dynamic>.from(item);
                    updated['progress'] = selectedProgress;
                    updated['evidence'] = selectedEvidence;

                    try {
                      await storage.saveContractorRecord(updated);

                      if (!mounted) return;

                      setState(() {
                        final index = contractors.indexWhere(
                          (record) => record['id'] == updated['id'],
                        );

                        if (index != -1) {
                          contractors[index] = updated;
                        }
                      });

                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Contractor record saved successfully.',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!dialogContext.mounted) return;

                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(content: Text('Save failed: $e')),
                      );
                    }
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  int performanceScore(Map<String, dynamic> item) {
    final progress = item['progress']?.toString() ?? '';
    final evidence = item['evidence']?.toString() ?? '';

    int progressScore;

    switch (progress) {
      case 'Completed':
        progressScore = 100;
        break;
      case 'In Progress':
        progressScore = 60;
        break;
      case 'Needs Rework':
        progressScore = 20;
        break;
      default:
        progressScore = 0;
    }

    int evidenceScore;

    switch (evidence) {
      case 'Reviewed - Demo':
        evidenceScore = 100;
        break;
      case 'Submitted - Demo':
        evidenceScore = 70;
        break;
      case 'Not Submitted':
        evidenceScore = 20;
        break;
      default:
        evidenceScore = 0;
    }

    return ((progressScore + evidenceScore) / 2).round();
  }

  void showDetails(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item['road']),
        content: SingleChildScrollView(
          child: Column(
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
              Text('Repair Progress: ${item['progress']}'),
              const SizedBox(height: 8),
              Text('Evidence: ${item['evidence']}'),
              const SizedBox(height: 8),
              Text('Remarks: ${item['remarks']}'),
              const SizedBox(height: 16),
              const Text(
                'DEMO RECORD: No official government record '
                'or repair evidence has been independently verified.',
                style: TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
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

    final completed = contractors
        .where((item) => item['progress'] == 'Completed')
        .length;

    final inProgress = contractors
        .where((item) => item['progress'] == 'In Progress')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RASTA AI - Contractor Accountability'),
        backgroundColor: const Color(0xFF176B45),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () async {
              await loadContractors();
              await loadOfficialTenders();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh records',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Contractor Accountability',
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Track road repair progress, tender details '
                    'and supporting evidence.',
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 18),
                  _buildOfficialTenderSection(),
                  const SizedBox(height: 18),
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
                            'DEMO MODE: Contractor progress and evidence records '
                            'are sample data. Tender listings below are portal-sourced '
                            'and require verification against original documents.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _summaryCard(
                          'Total Records',
                          '${contractors.length}',
                          Icons.assignment,
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _summaryCard(
                          'In Progress',
                          '$inProgress',
                          Icons.construction,
                          Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _summaryCard(
                          'Completed',
                          '$completed',
                          Icons.check_circle,
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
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
                    final color = progressColor(item['progress']);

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
                                const Text(
                                  'Repair Status: ',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Expanded(
                                  child: Text(
                                    item['progress'],
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Evidence: ${item['evidence']}'),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => showDetails(item),
                                  icon: const Icon(Icons.visibility),
                                  label: const Text('Details'),
                                ),
                                ElevatedButton.icon(
                                  onPressed: () => updateRecord(item),
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Update'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF176B45),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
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

  Widget _buildOfficialTenderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Government Tender Listings',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Poonthandalam Village | Kundrathur Block',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 12),

        if (isLoadingTenders) const Center(child: CircularProgressIndicator()),

        if (tenderError != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Could not load government tender listings: $tenderError',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ),

        if (!isLoadingTenders && tenderError == null && officialTenders.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('No tender listings found for this village.'),
            ),
          ),

        ...officialTenders.map((tender) {
          final value = tender['tender_value_inr'];
          final valueText = value is num
              ? 'ÃƒÂ¢Ã¢â‚¬Å¡Ã‚Â¹${value.toStringAsFixed(0)}'
              : 'Not available';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.account_balance, color: Color(0xFF176B45)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'PORTAL LISTING',
                          style: TextStyle(
                            color: Color(0xFF176B45),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tender['tender_title']?.toString() ?? 'Untitled tender',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Village: ${tender['village'] ?? 'Not available'}'),
                  Text(
                    'Department: ${tender['department'] ?? 'Not available'}',
                  ),
                  Text('Tender value: $valueText'),
                  Text(
                    'Work period: ${tender['work_period_days'] ?? 'Not available'} days',
                  ),
                  Text(
                    'Published: ${tender['published_date'] ?? 'Not available'}',
                  ),
                  Text(
                    'Submission deadline: ${tender['submission_deadline'] ?? 'Not available'}',
                  ),
                  Text(
                    'Contractor: ${tender['contractor_name'] ?? 'Not available'}',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Verification: ${tender['verification_status'] ?? 'Unknown'}',
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tender['remarks']?.toString() ?? '',
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Source: ${tender['source_name'] ?? 'Not available'}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

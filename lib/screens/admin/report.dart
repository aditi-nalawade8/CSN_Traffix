// --- lib/screens/admin/report_found.dart ---
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class AdminReportFoundScreen extends StatefulWidget {
  const AdminReportFoundScreen({super.key});

  @override
  State<AdminReportFoundScreen> createState() => _AdminReportFoundScreenState();
}

class _AdminReportFoundScreenState extends State<AdminReportFoundScreen> {
  late Future<List<Map<String, dynamic>>> _reports;

  @override
  void initState() {
    super.initState();
    _reports = fetchReports();
  }

  // Fetch all reports
  Future<List<Map<String, dynamic>>> fetchReports() async {
    try {
      final response = await supabase
          .from('violation_reports')
          .select()
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Failed to fetch reports: $e');
    }
  }

  // Update a report (example: mark description)
  Future<void> updateReport(String id, Map<String, dynamic> updatedData) async {
    try {
      final response = await supabase
          .from('violation_reports')
          .update(updatedData)
          .eq('id', id);

      if (response == null) {
        throw Exception('No rows updated');
      }

      // Refresh the report list
      setState(() {
        _reports = fetchReports();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin - Reports Found'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/admin/home'),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reports,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No reports found.'));
          }

          final reports = snapshot.data!;

          return ListView.builder(
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final report = reports[index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(
                    report['violation_type'] ?? 'No violation type',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(report['description'] ?? 'No description'),
                      const SizedBox(height: 4),
                      Text(
                        'Vehicle: ${report['vehicle_number'] ?? 'Unknown'}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Created at: ${report['created_at'] ?? ''}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      // Example: mark report as reviewed
                      updateReport(report['id'], {
                        'description': 'Reviewed by admin',
                      });
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

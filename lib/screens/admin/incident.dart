// --- lib/screens/admin/incident.dart ---
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class AdminIncidentScreen extends StatefulWidget {
  const AdminIncidentScreen({super.key});

  @override
  State<AdminIncidentScreen> createState() => _AdminIncidentScreenState();
}

class _AdminIncidentScreenState extends State<AdminIncidentScreen> {
  late Future<List<Map<String, dynamic>>> _incidents;

  @override
  void initState() {
    super.initState();
    _incidents = fetchIncidents();
  }

  // Fetch all incidents
  Future<List<Map<String, dynamic>>> fetchIncidents() async {
    try {
      final response = await supabase
          .from('incident_reports')
          .select()
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      throw Exception('Failed to fetch incidents: $e');
    }
  }

  // Update an incident (example: mark description)
  Future<void> updateIncident(
    String id,
    Map<String, dynamic> updatedData,
  ) async {
    try {
      final response = await supabase
          .from('incident_reports')
          .update(updatedData)
          .eq('id', id);

      if (response == null) {
        throw Exception('No rows updated');
      }

      // Refresh the incident list
      setState(() {
        _incidents = fetchIncidents();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incident updated successfully!')),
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
        title: const Text('Admin - Incident Reports'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go('/admin/home'),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _incidents,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No incidents found.'));
          }

          final incidents = snapshot.data!;

          return ListView.builder(
            itemCount: incidents.length,
            itemBuilder: (context, index) {
              final incident = incidents[index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(
                    incident['incident_type'] ?? 'No type provided',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(incident['description'] ?? 'No description'),
                      const SizedBox(height: 4),
                      Text(
                        'Location: ${incident['location'] ?? 'Unknown'}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Created at: ${incident['created_at'] ?? ''}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      // Example: mark incident as reviewed
                      updateIncident(incident['id'], {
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

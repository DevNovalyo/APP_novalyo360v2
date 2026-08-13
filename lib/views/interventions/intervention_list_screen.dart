import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/intervention_service.dart';
import '../../services/date_helper.dart';
import 'intervention_detail_screen.dart';
import '../../widgets/app_drawer.dart';

class InterventionListScreen extends StatefulWidget {
  const InterventionListScreen({super.key});

  @override
  State<InterventionListScreen> createState() => _InterventionListScreenState();
}

class _InterventionListScreenState extends State<InterventionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InterventionService>(context, listen: false).fetchInterventions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<InterventionService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Interventions'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: const AppDrawer(currentRoute: 'interventions'),
      body: service.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => service.fetchInterventions(),
              child: service.interventions.isEmpty
                  ? const Center(child: Text('No interventions found.'))
                  : ListView.builder(
                      itemCount: service.interventions.length,
                      itemBuilder: (context, index) {
                        final intervention = service.interventions[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              intervention.subject,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(intervention.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(intervention.statusName),
                                      backgroundColor: Colors.blue[50],
                                    ),
                                    const SizedBox(width: 8),
                                    if (intervention.plannedDate != null)
                                      Text(
                                        'Planifié le: ${DateHelper.formatIsoString(intervention.plannedDate)}',
                                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => InterventionDetailScreen(interventionId: intervention.id),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

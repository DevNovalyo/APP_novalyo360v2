import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/vp_visit_service.dart';
import '../../services/date_helper.dart';
import 'vp_visit_detail_screen.dart';
import '../../widgets/app_drawer.dart';

class VpVisitListScreen extends StatefulWidget {
  const VpVisitListScreen({super.key});

  @override
  State<VpVisitListScreen> createState() => _VpVisitListScreenState();
}

class _VpVisitListScreenState extends State<VpVisitListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<VpVisitService>(context, listen: false).fetchVpVisits();
    });
  }

  Color _parseColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) return Colors.purple;
    try {
      String hex = hexColor.replaceAll('#', '');
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return Colors.purple;
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<VpVisitService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Periodic Verifications (VP)'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: const AppDrawer(currentRoute: 'vp_visits'),
      body: service.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => service.fetchVpVisits(),
              child: service.visits.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        if (service.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              service.errorMessage!,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.7,
                          child: const Center(
                            child: Text('No VP visits found.'),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: service.visits.length,
                      itemBuilder: (context, index) {
                        final visit = service.visits[index];
                        final statusColor = _parseColor(visit.status?.color);

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              'Visit #${visit.id}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (visit.client?.raisonSociale != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    visit.client!.raisonSociale!,
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                ],
                                if (visit.notes != null && visit.notes!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(visit.notes!, maxLines: 2, overflow: TextOverflow.ellipsis),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                                      ),
                                      child: Text(
                                        visit.statusName,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (visit.visitDate != null)
                                      Text(
                                        'Date: ${DateHelper.formatIsoString(visit.visitDate!)}',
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
                                  builder: (_) => VpVisitDetailScreen(visitId: visit.id),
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

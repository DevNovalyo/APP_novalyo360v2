import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/repair_service.dart';
import '../../services/date_helper.dart';
import 'repair_detail_screen.dart';
import 'create_repair_screen.dart';
import '../../widgets/app_drawer.dart';

class RepairListScreen extends StatefulWidget {
  const RepairListScreen({super.key});

  @override
  State<RepairListScreen> createState() => _RepairListScreenState();
}

class _RepairListScreenState extends State<RepairListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RepairService>(context, listen: false).fetchRepairs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<RepairService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Repairs'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: const AppDrawer(currentRoute: 'repairs'),
      body: service.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => service.fetchRepairs(),
              child: service.repairs.isEmpty
                  ? const Center(child: Text('No repairs found.'))
                  : ListView.builder(
                      itemCount: service.repairs.length,
                      itemBuilder: (context, index) {
                        final repair = service.repairs[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              'Repair #${repair.id}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                if (repair.notes != null && repair.notes!.isNotEmpty)
                                  Text(repair.notes!, maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(repair.statusName),
                                      backgroundColor: Colors.orange[50],
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      DateHelper.formatIsoString(repair.createdAt),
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
                                  builder: (_) => RepairDetailScreen(repairId: repair.id),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateRepairScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

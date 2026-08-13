import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/repair_service.dart';
import '../../services/date_helper.dart';
import '../../models/repair.dart';

class RepairDetailScreen extends StatefulWidget {
  final int repairId;

  const RepairDetailScreen({super.key, required this.repairId});

  @override
  State<RepairDetailScreen> createState() => _RepairDetailScreenState();
}

class _RepairDetailScreenState extends State<RepairDetailScreen> {
  Repair? _repair;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    final service = Provider.of<RepairService>(context, listen: false);
    final repair = await service.fetchRepairDetail(widget.repairId);
    if (mounted) {
      setState(() {
        _repair = repair;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_repair != null ? 'Repair #${_repair!.id}' : 'Repair Details'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _repair == null
              ? const Center(child: Text('Failed to load repair details.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Repair #${_repair!.id}',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          if (_repair!.notes != null && _repair!.notes!.isNotEmpty) ...[
                            Text(
                              'Notes',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _repair!.notes!,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 24),
                          ],
                          const Divider(),
                          const SizedBox(height: 16),
                          _DetailRow(label: 'Status', value: _repair!.statusName),
                          _DetailRow(label: 'Created At', value: DateHelper.formatIsoStringWithTime(_repair!.createdAt)),
                          if (_repair!.clientName != null)
                            _DetailRow(label: 'Client', value: _repair!.clientName!),
                          if (_repair!.repairCost != null)
                            _DetailRow(label: 'Cost', value: '${_repair!.repairCost} €'),
                          if (_repair!.clientAddress != null)
                            _DetailRow(label: 'Client Address', value: _repair!.clientAddress!),
                          if (_repair!.deliveryAddress != null)
                            _DetailRow(label: 'Delivery Address', value: _repair!.deliveryAddress!),
                          
                          if (_repair!.issueSubject != null) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            const Text('Related Ticket', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 8),
                            _DetailRow(label: 'Subject', value: _repair!.issueSubject!),
                            if (_repair!.issueDescription != null)
                              _DetailRow(label: 'Description', value: _repair!.issueDescription!),
                            if (_repair!.translatedType != null)
                              _DetailRow(label: 'Type', value: _repair!.translatedType!),
                            if (_repair!.translatedCriticityClient != null)
                              _DetailRow(label: 'Criticity', value: _repair!.translatedCriticityClient!),
                          ],
                          
                          if (_repair!.equipments.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            const Text('Equipments', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 8),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _repair!.equipments.length,
                              itemBuilder: (context, index) {
                                final eq = _repair!.equipments[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(eq.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('Ref: ${eq.reference}${eq.serialNumber != null ? ' | S/N: ${eq.serialNumber}' : ''}'),
                                  trailing: eq.price != null ? Text('${eq.price} €', style: const TextStyle(fontWeight: FontWeight.bold)) : null,
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

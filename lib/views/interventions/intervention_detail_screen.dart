import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/intervention_service.dart';
import '../../services/date_helper.dart';
import '../../models/intervention.dart';

class InterventionDetailScreen extends StatefulWidget {
  final int interventionId;

  const InterventionDetailScreen({super.key, required this.interventionId});

  @override
  State<InterventionDetailScreen> createState() => _InterventionDetailScreenState();
}

class _InterventionDetailScreenState extends State<InterventionDetailScreen> {
  Intervention? _intervention;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    final service = Provider.of<InterventionService>(context, listen: false);
    final intervention = await service.fetchInterventionDetail(widget.interventionId);
    if (mounted) {
      setState(() {
        _intervention = intervention;
        _isLoading = false;
      });
    }
  }

  Color _parseColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) return Colors.grey;
    try {
      String hex = hexColor.replaceAll('#', '');
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      return Color(int.parse(hex, radix: 16));
    } catch (e) {
      return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_intervention != null ? 'Intervention #${_intervention!.id}' : 'Intervention Details'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _intervention == null
              ? const Center(child: Text('Failed to load intervention details.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _intervention!.subject,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              if (_intervention!.description.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                Text(
                                  _intervention!.description,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  _StatusChip(
                                    label: _intervention!.statusName,
                                    color: _parseColor(_intervention!.status?.color),
                                  ),
                                  const SizedBox(width: 8),
                                  _StatusChip(
                                    label: _intervention!.stateName,
                                    color: _parseColor(_intervention!.state?.color),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              const Divider(),
                              const SizedBox(height: 16),
                              _DetailRow(label: 'Type', value: _intervention!.typeName),
                              if (_intervention!.plannedDate != null)
                                _DetailRow(label: 'Date', value: DateHelper.formatIsoString(_intervention!.plannedDate!)),
                              if (_intervention!.clientName != null)
                                _DetailRow(label: 'Client', value: _intervention!.clientName!),
                              if (_intervention!.clientAddress != null)
                                _DetailRow(label: 'Address', value: _intervention!.clientAddress!),
                              if (_intervention!.priority != null)
                                _DetailRow(label: 'Priority', value: _intervention!.priority!),
                              if (_intervention!.criticityExternal != null)
                                _DetailRow(label: 'Criticity', value: _intervention!.criticityExternal!),
                              if (_intervention!.severityName != null)
                                _DetailRow(label: 'Severity', value: _intervention!.severityName!),
                              if (_intervention!.estimatedDuration != null)
                                _DetailRow(label: 'Est. Duration', value: '${_intervention!.estimatedDuration} min'),
                              _DetailRow(label: 'Is Planned', value: _intervention!.isPlanned ? 'Yes' : 'No'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_intervention!.assignedUsers.isNotEmpty) ...[
                        Text(
                          'Assigned Technicians',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _intervention!.assignedUsers.length,
                            itemBuilder: (context, index) {
                              final user = _intervention!.assignedUsers[index];
                              final userColor = _parseColor(user.color);
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: userColor.withValues(alpha: 0.2),
                                  child: Text(
                                    user.identifier ?? user.firstName.characters.take(1).toString(),
                                    style: TextStyle(color: userColor, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                title: Text(user.fullName),
                                subtitle: Text(user.email),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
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

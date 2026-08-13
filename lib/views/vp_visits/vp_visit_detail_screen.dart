import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/vp_visit_service.dart';
import '../../services/date_helper.dart';
import '../../models/vp_visit.dart';

class VpVisitDetailScreen extends StatefulWidget {
  final int visitId;

  const VpVisitDetailScreen({super.key, required this.visitId});

  @override
  State<VpVisitDetailScreen> createState() => _VpVisitDetailScreenState();
}

class _VpVisitDetailScreenState extends State<VpVisitDetailScreen> {
  VpVisit? _visit;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    final service = Provider.of<VpVisitService>(context, listen: false);
    final visit = await service.fetchVpVisitDetail(widget.visitId);
    if (mounted) {
      setState(() {
        _visit = visit;
        _isLoading = false;
      });
    }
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
    return Scaffold(
      appBar: AppBar(
        title: Text(_visit != null ? 'Visit #${_visit!.id}' : 'Visit Details'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _visit == null
              ? const Center(child: Text('Failed to load visit details.'))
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Visit #${_visit!.id}',
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  _StatusChip(
                                    label: _visit!.statusName,
                                    color: _parseColor(_visit!.status?.color),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              if (_visit!.client != null) ...[
                                Text(
                                  'Client Information',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _visit!.client!.raisonSociale ?? 'Unknown Client',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                if (_visit!.client!.fullAddress != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      _visit!.client!.fullAddress!,
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ),
                                const SizedBox(height: 24),
                              ],
                              if (_visit!.notes != null && _visit!.notes!.isNotEmpty) ...[
                                Text(
                                  'Notes',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _visit!.notes!,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 24),
                              ],
                              const Divider(),
                              const SizedBox(height: 16),
                              if (_visit!.visitDate != null)
                                _DetailRow(label: 'Visit Date', value: DateHelper.formatIsoString(_visit!.visitDate!)),
                              if (_visit!.plannedDateFormatted != null)
                                _DetailRow(label: 'Planned Date', value: _visit!.plannedDateFormatted!),
                              if (_visit!.toBePlannedBeforeFormatted != null)
                                _DetailRow(label: 'To be planned before', value: _visit!.toBePlannedBeforeFormatted!),
                              _DetailRow(label: 'Is Planned', value: _visit!.isPlanned ? 'Yes' : 'No'),
                              if (_visit!.pdfUrl != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      // TODO: Implement PDF opening
                                    },
                                    icon: const Icon(Icons.picture_as_pdf),
                                    label: const Text('View Report PDF'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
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

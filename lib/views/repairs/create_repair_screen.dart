import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/repair_service.dart';
import '../../services/ticket_service.dart';

class CreateRepairScreen extends StatefulWidget {
  const CreateRepairScreen({super.key});

  @override
  State<CreateRepairScreen> createState() => _CreateRepairScreenState();
}

class _CreateRepairScreenState extends State<CreateRepairScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  int? _selectedTicketId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TicketService>(context, listen: false).fetchTickets();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final repairService = Provider.of<RepairService>(context, listen: false);
      
      final success = await repairService.createRepair({
        'issue_id': _selectedTicketId ?? 1,
        'status_id': 1, // Default status
        'notes': _notesController.text.trim(),
      });

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Repair request submitted!')),
        );
        Navigator.pop(context);
      } else if (mounted && repairService.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(repairService.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketService = Provider.of<TicketService>(context);
    final repairService = Provider.of<RepairService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Repair'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ticketService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ticket Dropdown
                    DropdownButtonFormField<int>(
                      initialValue: _selectedTicketId,
                      decoration: InputDecoration(
                        labelText: 'Link to Ticket',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: ticketService.tickets.map((ticket) {
                        return DropdownMenuItem<int>(
                          value: ticket.id,
                          child: Text('Ticket #${ticket.id} - ${ticket.subject}'),
                        );
                      }).toList(),
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a ticket';
                        }
                        return null;
                      },
                      onChanged: (val) => setState(() => _selectedTicketId = val),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: 'Notes',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter some notes';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    ElevatedButton(
                      onPressed: repairService.isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                      child: repairService.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Submit Request',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

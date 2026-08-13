import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/ticket_service.dart';
import '../../services/lookup_service.dart';
import '../../services/profile_service.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  int? _selectedClient;
  int? _selectedIssueType;
  int? _selectedCategory;
  int? _selectedCriticity;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LookupService>(context, listen: false).fetchLookups();
      Provider.of<ProfileService>(context, listen: false).fetchProfile();
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final ticketService = Provider.of<TicketService>(context, listen: false);
      final lookupService = Provider.of<LookupService>(context, listen: false);
      final lookups = lookupService.lookups;
      
      final clientId = _selectedClient ?? 
          (lookups != null && lookups.clients.isNotEmpty ? lookups.clients.first.id : 1);
      
      final success = await ticketService.createTicket({
        'client_id': clientId,
        'issue_type_id': _selectedIssueType ?? 1,
        'category_id': _selectedCategory ?? 1,
        'issue_criticity_client_id': _selectedCriticity ?? 1,
        'subject': _subjectController.text.trim(),
        'description': _descriptionController.text.trim(),
      });

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket created successfully!')),
        );
        Navigator.pop(context);
      } else if (mounted && ticketService.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ticketService.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lookupService = Provider.of<LookupService>(context);
    final ticketService = Provider.of<TicketService>(context);
    final profileService = Provider.of<ProfileService>(context);
    final lookups = lookupService.lookups;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Ticket'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: (lookupService.isLoading || profileService.isLoading)
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _subjectController,
                      decoration: InputDecoration(
                        labelText: 'Subject',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a subject';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a description';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Client Dropdown
                    DropdownButtonFormField<int>(
                      initialValue: _selectedClient ?? (lookups != null && lookups.clients.isNotEmpty ? lookups.clients.first.id : null),
                      decoration: InputDecoration(
                        labelText: 'Client',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: lookups?.clients.map((item) {
                        return DropdownMenuItem<int>(
                          value: item.id,
                          child: Text(item.name),
                        );
                      }).toList() ?? [],
                      onChanged: (val) => setState(() => _selectedClient = val),
                    ),
                    const SizedBox(height: 16),

                    // Issue Type Dropdown
                    DropdownButtonFormField<int>(
                      initialValue: _selectedIssueType,
                      decoration: InputDecoration(
                        labelText: 'Issue Type',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: lookups?.issueTypes.map((item) {
                        return DropdownMenuItem<int>(
                          value: item.id,
                          child: Text(item.name),
                        );
                      }).toList() ?? [
                        const DropdownMenuItem(value: 1, child: Text('Default Type'))
                      ],
                      onChanged: (val) => setState(() => _selectedIssueType = val),
                    ),
                    const SizedBox(height: 16),

                    // Category Dropdown
                    DropdownButtonFormField<int>(
                      initialValue: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: lookups?.categories.map((item) {
                        return DropdownMenuItem<int>(
                          value: item.id,
                          child: Text(item.name),
                        );
                      }).toList() ?? [
                        const DropdownMenuItem(value: 1, child: Text('Default Category'))
                      ],
                      onChanged: (val) => setState(() => _selectedCategory = val),
                    ),
                    const SizedBox(height: 16),

                    // Criticity Dropdown
                    DropdownButtonFormField<int>(
                      initialValue: _selectedCriticity,
                      decoration: InputDecoration(
                        labelText: 'Criticity',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: lookups?.criticities.map((item) {
                        return DropdownMenuItem<int>(
                          value: item.id,
                          child: Text(item.name),
                        );
                      }).toList() ?? [
                        const DropdownMenuItem(value: 1, child: Text('Default Criticity'))
                      ],
                      onChanged: (val) => setState(() => _selectedCriticity = val),
                    ),
                    const SizedBox(height: 32),

                    ElevatedButton(
                      onPressed: ticketService.isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                      child: ticketService.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'Submit Ticket',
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

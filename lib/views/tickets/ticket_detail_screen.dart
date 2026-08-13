import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/ticket_service.dart';
import '../../services/date_helper.dart';
import '../../models/ticket.dart';

class TicketDetailScreen extends StatefulWidget {
  final int ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  Ticket? _ticket;
  bool _isLoading = true;
  final _messageController = TextEditingController();
  final _subjectController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    final ticketService = Provider.of<TicketService>(context, listen: false);
    final ticket = await ticketService.fetchTicketDetail(widget.ticketId);
    if (mounted) {
      setState(() {
        _ticket = ticket;
        _isLoading = false;
      });
    }
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final ticketService = Provider.of<TicketService>(context, listen: false);
    final success = await ticketService.addMessage(
      widget.ticketId,
      _subjectController.text.trim().isEmpty ? 'Re: ${_ticket?.subject}' : _subjectController.text.trim(),
      _messageController.text.trim(),
    );

    if (success && mounted) {
      _messageController.clear();
      _subjectController.clear();
      _fetchDetail(); // Refresh
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message sent!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_ticket != null ? 'Ticket #${_ticket!.id}' : 'Ticket Details'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ticket == null
              ? const Center(child: Text('Failed to load ticket details.'))
              : Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Ticket Info Card
                            Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _ticket!.subject,
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(_ticket!.description),
                                    const SizedBox(height: 16),
                                    
                                    // Badges for Type and Criticity
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        if (_ticket!.translatedType != null)
                                          _buildBadge(_ticket!.translatedType!, Colors.blue[100]!, Colors.blue[900]!),
                                        if (_ticket!.translatedCriticityClient != null)
                                          _buildBadge(_ticket!.translatedCriticityClient!, Colors.orange[100]!, Colors.orange[900]!),
                                        _buildBadge(_ticket!.statusName, Colors.green[100]!, Colors.green[900]!),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    Text('Client: ${_ticket!.clientName}', style: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.bold)),
                                    if (_ticket!.clientAddress != null) ...[
                                      const SizedBox(height: 4),
                                      Text('Address: ${_ticket!.clientAddress}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                                    ],
                                    
                                    if (_ticket!.internalNotes != null && _ticket!.internalNotes!.isNotEmpty) ...[
                                      const SizedBox(height: 16),
                                      const Divider(),
                                      const SizedBox(height: 8),
                                      const Text('Internal Notes:', style: TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(_ticket!.internalNotes!, style: TextStyle(color: Colors.grey[800], fontStyle: FontStyle.italic)),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // State Changes
                            if (_ticket!.stateChanges.isNotEmpty) ...[
                              Text('State History', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 110,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _ticket!.stateChanges.length,
                                  itemBuilder: (context, index) {
                                    final change = _ticket!.stateChanges[index];
                                    String? notePreview;
                                    if (change.note != null && change.note!.isNotEmpty) {
                                      notePreview = change.note!.length > 50 ? '${change.note!.substring(0, 50)}...' : change.note;
                                    }

                                    return SizedBox(
                                      width: 200,
                                      child: Card(
                                        color: Colors.deepPurple[50],
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                change.stateName,
                                                style: const TextStyle(fontWeight: FontWeight.bold),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                DateHelper.formatIsoStringWithTime(change.createdAt),
                                                style: const TextStyle(fontSize: 10),
                                              ),
                                              if (notePreview != null) ...[
                                                const SizedBox(height: 4),
                                                Text(
                                                  notePreview,
                                                  style: const TextStyle(fontSize: 9, fontStyle: FontStyle.italic),
                                                  maxLines: 3,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Messages
                            Text('Messages', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            _ticket!.messages.isEmpty
                                ? const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Center(child: Text('No messages yet.')),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: _ticket!.messages.length,
                                    itemBuilder: (context, index) {
                                      final msg = _ticket!.messages[index];
                                      final isMe = msg.isFromClient;

                                      return Align(
                                        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(vertical: 4),
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isMe ? Colors.deepPurple[100] : Colors.grey[200],
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              if (msg.subject != null && msg.subject!.isNotEmpty)
                                                Text(
                                                  msg.subject!,
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                                ),
                                              const SizedBox(height: 4),
                                              Text(msg.message),
                                              const SizedBox(height: 4),
                                              Text(
                                                DateHelper.formatIsoStringWithTime(msg.createdAt),
                                                style: TextStyle(fontSize: 8, color: Colors.grey[700]),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ],
                        ),
                      ),
                    ),

                    // Message Input
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, -2)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              decoration: InputDecoration(
                                hintText: 'Type a message...',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.send, color: Colors.deepPurple),
                            onPressed: _sendMessage,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildBadge(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}

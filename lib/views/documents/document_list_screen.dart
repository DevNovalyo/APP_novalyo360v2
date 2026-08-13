import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/document_service.dart';
import '../../widgets/app_drawer.dart';

class DocumentListScreen extends StatefulWidget {
  const DocumentListScreen({super.key});

  @override
  State<DocumentListScreen> createState() => _DocumentListScreenState();
}

class _DocumentListScreenState extends State<DocumentListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DocumentService>(context, listen: false).fetchDocuments();
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<DocumentService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Documents'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: const AppDrawer(currentRoute: 'documents'),
      body: service.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => service.fetchDocuments(),
              child: service.documents.isEmpty
                  ? const Center(child: Text('No documents found.'))
                  : ListView.builder(
                      itemCount: service.documents.length,
                      itemBuilder: (context, index) {
                        final doc = service.documents[index];

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: const Icon(Icons.description, size: 40, color: Colors.deepPurple),
                            title: Text(
                              doc.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(doc.fileSize ?? 'Unknown size'),
                            trailing: IconButton(
                              icon: const Icon(Icons.download, color: Colors.deepPurple),
                              onPressed: () {
                                // In a real app, this would trigger a download or open a URL.
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Downloading ${doc.name}...')),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

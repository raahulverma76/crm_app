import 'package:flutter/material.dart';
import '../services/file_import_service.dart';
import '../models/contact_item.dart';

class PasteImportPage extends StatefulWidget {
  @override
  State<PasteImportPage> createState() => _PasteImportPageState();
}

class _PasteImportPageState extends State<PasteImportPage> {
  final TextEditingController _pasteController = TextEditingController();
  List<ContactItem> importedContacts = [];

  void importFromPaste() {
    String text = _pasteController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please paste some text!")),
      );
      return;
    }

    // Call your function
    List<ContactItem> parsed =
    FileImportService.parsePastedText(text);

    setState(() {
      importedContacts = parsed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Paste Numbers"),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Paste TextField
            TextField(
              controller: _pasteController,
              maxLines: 6,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Paste numbers here...\nExample:\n9876543210\nRahul,9876543210",
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: importFromPaste,
              child: Text("Import Numbers"),
            ),

            SizedBox(height: 20),

            // Show imported contacts
            Expanded(
              child: ListView.builder(
                itemCount: importedContacts.length,
                itemBuilder: (context, index) {
                  final item = importedContacts[index];
                  return ListTile(

                    subtitle: Text(item.phone),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

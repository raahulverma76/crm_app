import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../models/contact_item.dart';
import '../services/file_import_service.dart';
import '../widgets/contact_tile.dart';

class CallManagerPage extends StatefulWidget {
  @override
  _CallManagerPageState createState() => _CallManagerPageState();
}

class _CallManagerPageState extends State<CallManagerPage> {
  List<ContactItem> contacts = [];

  // Extended labels (Option B)
  final List<String> availableLabels = [
    "Called",
    "Messaged",
    "Busy",
    "No Response",
    "Follow-up",
    "Converted",
    "Not Interested",
    "Wrong Number",
    "Pending",
  ];

  String filterLabel = "All"; // For filtering

  // -------------------------------------------
  // IMPORT FROM FILE
  // -------------------------------------------
  Future<void> importFile() async {
    final pick = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt', 'csv', 'xls', 'xlsx'],
    );
    if (pick == null) return;

    final parsed = await FileImportService.parseFile(pick.files.single.path!);
    setState(() => contacts.addAll(parsed));
  }

  // -------------------------------------------
  // IMPORT FROM PASTED TEXT
  // -------------------------------------------
  void pasteNumbers() {
    final ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Paste Numbers"),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: "Example:\n9876543210\nRahul,9876543210",
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
          TextButton(
            onPressed: () {
              final parsed = FileImportService.parsePastedText(ctrl.text.trim());
              setState(() => contacts.addAll(parsed));
              Navigator.pop(ctx);
            },
            child: Text("Import"),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------
  // MANUALLY ADD CONTACT
  // -------------------------------------------
  void addManual() {
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Add Contact"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: phoneCtrl, decoration: InputDecoration(hintText: "Phone")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
          TextButton(
            onPressed: () {
              final phone = phoneCtrl.text.trim();
              if (phone.isEmpty) return;
              setState(() {
                contacts.add(ContactItem(phone: phone, labels: []));
              });
              Navigator.pop(ctx);
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------
  // CALL CONTACT
  // -------------------------------------------
  Future<void> callNumber(ContactItem c) async {
    final uri = Uri.parse('tel:${c.phone}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      setState(() {
        if (!c.labels.contains("Called")) c.labels.add("Called");
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot launch dialer')));
    }
  }

  // -------------------------------------------
  // MESSAGE WHATSAPP
  // -------------------------------------------
  Future<void> messageWhatsApp(ContactItem c) async {
    final uri = Uri.parse("https://wa.me/${c.phone}");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      setState(() {
        if (!c.labels.contains("Messaged")) c.labels.add("Messaged");
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot open WhatsApp')));
    }
  }

  // -------------------------------------------
  // EDIT REMARKS
  // -------------------------------------------
  void editRemarks(ContactItem c) {
    final ctrl = TextEditingController(text: c.remarks);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Remarks"),
        content: TextField(controller: ctrl, maxLines: 4),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
          TextButton(
            onPressed: () {
              setState(() => c.remarks = ctrl.text);
              Navigator.pop(ctx);
            },
            child: Text("Save"),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------
  // BOTTOM SHEET OPTIONS
  // -------------------------------------------
  void openDetails(ContactItem c) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // header
            Text(c.phone, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),

            // label chips (toggle)
            Wrap(
              spacing: 8,
              children: availableLabels.map((lbl) => _labelChoice(c, lbl)).toList(),
            ),
            SizedBox(height: 8),

            // actions row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(onPressed: () => callNumber(c), child: Text("Call")),
                ElevatedButton(onPressed: () => messageWhatsApp(c), child: Text("WhatsApp")),
                ElevatedButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: c.phone));
                    Navigator.pop(context);
                  },
                  child: Text("Copy"),
                ),
              ],
            ),

            SizedBox(height: 8),
            ElevatedButton(onPressed: () => editRemarks(c), child: Text("Remarks")),
          ],
        ),
      ),
    );
  }

  Widget _labelChoice(ContactItem c, String label) {
    final isSelected = c.labels.contains(label);
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          if (isSelected) {
            c.labels.remove(label);
          } else {
            if (!c.labels.contains(label)) c.labels.add(label);
          }
        });
      },
    );
  }

  // -------------------------------------------
  // FILTERED CONTACT LIST
  // -------------------------------------------
  List<ContactItem> get filteredContacts {
    if (filterLabel == "All") return contacts;
    return contacts.where((c) => c.labels.contains(filterLabel)).toList();
  }

  // -------------------------------------------
  // UI
  // -------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Call Manager"),
        actions: [
          // FILE IMPORT
          IconButton(icon: Icon(Icons.upload_file), onPressed: importFile),

          // PASTE NUMBERS
          IconButton(icon: Icon(Icons.paste), onPressed: pasteNumbers),

          // FILTER
          PopupMenuButton<String>(
            onSelected: (v) => setState(() => filterLabel = v),
            itemBuilder: (ctx) => ["All", ...availableLabels]
                .map((e) => PopupMenuItem(value: e, child: Text(e)))
                .toList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: addManual,
      ),
      body: filteredContacts.isEmpty
          ? Center(child: Text("No Contacts"))
          : ListView.builder(
        itemCount: filteredContacts.length,
        itemBuilder: (_, i) {
          final c = filteredContacts[i];
          return ContactTile(
            contact: c,
            onCall: () => callNumber(c),
            onTap: () => openDetails(c),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/contact_item.dart';

class ContactTile extends StatelessWidget {
  final ContactItem contact;
  final VoidCallback onCall;
  final VoidCallback onTap;

  ContactTile({
    required this.contact,
    required this.onCall,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(contact.phone),

            // -----------------------------------------
            // SHOW MULTIPLE LABELS (Chips)
            // -----------------------------------------
            if (contact.labels.isNotEmpty)
              Wrap(
                spacing: 6,
                children: contact.labels
                    .map((lbl) => Chip(label: Text(lbl)))
                    .toList(),
              ),

            // -----------------------------------------
            // SHOW REMARKS
            // -----------------------------------------
            if (contact.remarks.isNotEmpty)
              Text("Remarks: ${contact.remarks}"),
          ],
        ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: Icon(Icons.call), onPressed: onCall),
          ],
        ),

        onTap: onTap,
      ),
    );
  }
}

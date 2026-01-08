import 'dart:io';
import 'package:excel/excel.dart';
import '../models/contact_item.dart';

class FileImportService {
  static Future<List<ContactItem>> parseFile(String path) async {
    final file = File(path);
    List<ContactItem> parsed = [];

    // TXT / CSV
    if (path.endsWith('.txt') || path.endsWith('.csv')) {
      final lines = await file.readAsLines();
      for (var line in lines) {
        final t = line.trim();
        if (t.isEmpty) continue;

        if (!t.contains(',')) {
          parsed.add(ContactItem( phone: t));
        } else {
          final parts = t.split(',');
          parsed.add(ContactItem( phone: parts[1].trim()));
        }
      }
    }

    // EXCEL FILES
    else if (path.endsWith('.xls') || path.endsWith('.xlsx')) {
      final bytes = file.readAsBytesSync();
      final excel = Excel.decodeBytes(bytes);

      for (var table in excel.tables.keys) {
        for (var row in excel.tables[table]!.rows) {
          if (row.isEmpty) continue;


          final phone = row.length > 1 && row[1] != null
              ? row[1]!.value.toString().trim()
              : "";

          if ( phone.isEmpty) continue;

          parsed.add(ContactItem( phone: phone));
        }
      }
    }

    return parsed;
  }

static List<ContactItem> parsePastedText(String text) {
List<ContactItem> parsed = [];

final lines = text.split('\n'); // each line
for (var line in lines) {
final t = line.trim();
if (t.isEmpty) continue;

// If only number (no comma)
if (!t.contains(',')) {
parsed.add(ContactItem( phone: t));
} else {
// name, number
final parts = t.split(',');
final name = parts[0].trim();
final phone = parts[1].trim();
parsed.add(ContactItem( phone: phone));
}
}

return parsed;
}
}
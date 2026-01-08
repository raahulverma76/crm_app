class ContactItem {
  String phone;
  List<String> labels;     // <-- IMPORTANT: list of labels
  String remarks;
  String? recordingPath;

  ContactItem({
    required this.phone,
    this.labels = const [],   // <-- IMPORTANT
    this.remarks = '',
    this.recordingPath,
  });
}

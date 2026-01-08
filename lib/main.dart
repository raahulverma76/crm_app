
import 'package:flutter/material.dart';
import 'screens/call_manager_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Call Manager',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: CallManagerPage(),
    );
  }
}

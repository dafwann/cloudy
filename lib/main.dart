import 'package:flutter/material.dart';
import 'core/theme.dart';

void main() {
  runApp(const CloudyApp());
}

/// Widget root aplikasi Cloudy · Air Quality App.
class CloudyApp extends StatelessWidget {
  const CloudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cloudy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const Scaffold(
        body: Center(
          child: Text('Cloudy'),
        ),
      ),
    );
  }
}

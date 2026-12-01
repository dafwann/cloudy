import 'package:flutter/material.dart';
import '../models/city_report.dart';

/// Layar detail polutan & cuaca (akan dilengkapi pada fase berikutnya).
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.report});

  final CityReport report;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail ${report.place.name}')),
      body: Center(
        child: Text('AQI ${report.place.name}: ${report.air.aqi}'),
      ),
    );
  }
}

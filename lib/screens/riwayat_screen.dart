import 'package:flutter/material.dart';

/// Layar riwayat pencarian (akan dilengkapi pada fase berikutnya).
class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key, required this.searchRequest});

  final ValueNotifier<String?> searchRequest;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Riwayat Pencarian'),
      ),
    );
  }
}

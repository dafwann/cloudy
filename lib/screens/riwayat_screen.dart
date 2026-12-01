import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/aqi_utils.dart';
import '../core/theme.dart';
import '../models/history_item.dart';
import '../services/history_database.dart';
import '../widgets/mascot_awan.dart';
import '../widgets/sheet_container.dart';

/// Layar riwayat pencarian kota yang tersimpan di SQLite.
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({
    super.key,
    required this.searchRequest,
    this.historyVersion,
  });

  final ValueNotifier<String?> searchRequest;
  final ValueListenable<int>? historyVersion;

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  late Future<List<HistoryItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = HistoryDatabase.instance.getAll();
    widget.historyVersion?.addListener(_reload);
  }

  @override
  void dispose() {
    widget.historyVersion?.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _future = HistoryDatabase.instance.getAll();
    });
  }

  Future<void> _deleteItem(HistoryItem item) async {
    if (item.id != null) {
      await HistoryDatabase.instance.delete(item.id!);
    }
    _reload();
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Hapus semua riwayat?',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        content: const Text(
          'Seluruh daftar kota yang pernah dicari akan dihapus.',
          style: TextStyle(color: AppColors.muted),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.aqiUnhealthy,
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await HistoryDatabase.instance.clearAll();
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = math.max(36.0, MediaQuery.of(context).padding.top + 12.0);

    return FutureBuilder<List<HistoryItem>>(
      future: _future,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <HistoryItem>[];
        final isWaiting = snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;
        final subtitle = items.isEmpty
            ? 'Belum ada pencarian'
            : '${items.length} pencarian terakhir';

        return Stack(
          fit: StackFit.expand,
          children: [
            // Header band gradien Sky -> Light tinggi 170 dengan 2 awan dekoratif
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 170,
              child: CustomPaint(
                painter: _HeaderCloudPainter(),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, topPad, 20, 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Riwayat',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deep,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (items.isNotEmpty)
                        TextButton(
                          onPressed: _confirmClearAll,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                          ),
                          child: const Text(
                            'Hapus semua',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Sheet putih mulai y = 150
            Positioned.fill(
              top: 150,
              child: SheetContainer(
                expand: true,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: isWaiting
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : items.isEmpty
                        ? _buildEmptyState()
                        : _buildHistoryList(items),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 40, bottom: 112),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          MascotAwan(size: 164, mood: 'sleep'),
          SizedBox(height: 16),
          Text(
            'Belum ada riwayat',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Kota yang berhasil dicari akan muncul di sini',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(List<HistoryItem> items) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 112),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == items.length) {
          return const Padding(
            padding: EdgeInsets.only(top: 10, bottom: 8),
            child: Text(
              'Tap item untuk mencari ulang kota',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          );
        }

        final item = items[index];
        final cat = categoryOf(item.aqi);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Dismissible(
            key: ValueKey('history_${item.id ?? item.kota}_$index'),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => _deleteItem(item),
            background: Container(
              height: 72,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: AppColors.aqiUnhealthy.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.aqiUnhealthy,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                widget.searchRequest.value = item.kota;
              },
              child: Container(
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line, width: 1.2),
                ),
                child: Row(
                  children: [
                    // Strip warna kategori di tepi kiri
                    Container(
                      width: 6,
                      height: 72,
                      decoration: BoxDecoration(
                        color: cat.warna,
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(19),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Lingkaran berwarna berisi angka AQI
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: cat.warna,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${item.aqi}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.kota,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.waktu} · ${cat.nama}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _deleteItem(item),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.aqiUnhealthy,
                        size: 22,
                      ),
                      tooltip: 'Hapus',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeaderCloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.sky, AppColors.light],
        ).createShader(rect),
    );

    final cloudPaint = Paint()..color = AppColors.white.withValues(alpha: 0.72);
    _drawCloud(canvas, Offset(size.width * 0.14, 24), 0.75, cloudPaint);
    _drawCloud(canvas, Offset(size.width * 0.84, 58), 1.0, cloudPaint);
  }

  void _drawCloud(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: 64 * scale, height: 22 * scale),
        Radius.circular(11 * scale),
      ),
      paint,
    );
    canvas.drawCircle(
      center + Offset(-12 * scale, -8 * scale),
      13 * scale,
      paint,
    );
    canvas.drawCircle(
      center + Offset(2 * scale, -13 * scale),
      16 * scale,
      paint,
    );
    canvas.drawCircle(
      center + Offset(15 * scale, -7 * scale),
      11 * scale,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

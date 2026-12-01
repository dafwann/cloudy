/// Model satu baris riwayat pencarian kota di database SQLite.
class HistoryItem {
  const HistoryItem({
    this.id,
    required this.kota,
    required this.aqi,
    required this.waktu,
  });

  final int? id;
  final String kota;
  final int aqi;
  final String waktu;

  /// Mengonversi objek ke Map untuk disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'kota': kota,
      'aqi': aqi,
      'waktu': waktu,
    };
  }

  /// Membentuk objek [HistoryItem] dari baris hasil query SQLite.
  factory HistoryItem.fromMap(Map<String, dynamic> map) {
    return HistoryItem(
      id: (map['id'] as num?)?.toInt(),
      kota: (map['kota'] as String?) ?? '',
      aqi: (map['aqi'] as num?)?.toInt() ?? 0,
      waktu: (map['waktu'] as String?) ?? '',
    );
  }

  /// Memformat [DateTime] menjadi teks siap tampil, misal `29 Nov 2026, 15:02`.
  static String formatWaktu(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final month = months[dt.month - 1];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} $month ${dt.year}, $hour:$minute';
  }
}

import 'package:flutter/material.dart';
import 'theme.dart';

/// Mood ekspresi maskot Awan sesuai kondisi udara atau state layar.
enum MascotMood { happy, wave, mask, sad, sleep }

/// Representasi kategori kualitas udara berdasarkan standar US AQI.
class AqiCategory {
  const AqiCategory({
    required this.max,
    required this.nama,
    required this.namaPanjang,
    required this.warna,
    required this.saran,
    required this.mood,
  });

  final int max;
  final String nama;
  final String namaPanjang;
  final Color warna;
  final String saran;
  final MascotMood mood;
}

/// Daftar kategori US AQI berurutan dari nilai terendah ke tertinggi.
const List<AqiCategory> aqiCategories = [
  AqiCategory(
    max: 50,
    nama: 'Baik',
    namaPanjang: 'Baik',
    warna: AppColors.aqiGood,
    saran: 'Udara bersih. Aman untuk semua aktivitas.',
    mood: MascotMood.happy,
  ),
  AqiCategory(
    max: 100,
    nama: 'Sedang',
    namaPanjang: 'Sedang',
    warna: AppColors.aqiModerate,
    saran: 'Cukup baik. Orang sangat sensitif sebaiknya waspada.',
    mood: MascotMood.happy,
  ),
  AqiCategory(
    max: 150,
    nama: 'Sensitif',
    namaPanjang: 'Tidak sehat bagi kelompok sensitif',
    warna: AppColors.aqiSensitive,
    saran: 'Kelompok sensitif kurangi aktivitas berat.',
    mood: MascotMood.mask,
  ),
  AqiCategory(
    max: 200,
    nama: 'Tidak sehat',
    namaPanjang: 'Tidak sehat',
    warna: AppColors.aqiUnhealthy,
    saran: 'Gunakan masker saat di luar ruangan.',
    mood: MascotMood.mask,
  ),
  AqiCategory(
    max: 300,
    nama: 'Sangat tidak sehat',
    namaPanjang: 'Sangat tidak sehat',
    warna: AppColors.aqiVeryUnhealthy,
    saran: 'Hindari aktivitas di luar ruangan.',
    mood: MascotMood.mask,
  ),
  AqiCategory(
    max: 500,
    nama: 'Berbahaya',
    namaPanjang: 'Berbahaya',
    warna: AppColors.aqiHazardous,
    saran: 'Tetap berada di dalam ruangan.',
    mood: MascotMood.mask,
  ),
];

/// Mengembalikan kategori US AQI yang sesuai untuk nilai [aqi].
AqiCategory categoryOf(int aqi) {
  for (final category in aqiCategories) {
    if (aqi <= category.max) {
      return category;
    }
  }
  return aqiCategories.last;
}

/// Menentukan nama polutan dominan dari peta sub-indeks US AQI.
String dominantName(Map<String, double?> subIndices) {
  String? bestName;
  double bestValue = -1;

  subIndices.forEach((name, value) {
    if (value != null && value > bestValue) {
      bestValue = value;
      bestName = name;
    }
  });

  return bestName ?? '-';
}

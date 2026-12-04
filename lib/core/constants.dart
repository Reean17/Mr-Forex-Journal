import 'package:flutter/material.dart';

/// Konstanta global aplikasi Forex Journal.
class AppInfo {
  static const String appName = 'Forex Journal';
  static const String version = '0.1.0';
}

/// Arah posisi trading.
class TradeDirection {
  static const String buy = 'BUY';
  static const String sell = 'SELL';
  static const List<String> values = [buy, sell];
}

/// Status trade.
class TradeStatus {
  static const String open = 'open';
  static const String closed = 'closed';
}

/// Warna tema untuk konsistensi visual.
class AppColors {
  static const Color profit = Color(0xFF16A34A); // hijau
  static const Color loss = Color(0xFFDC2626); // merah
  static const Color buy = Color(0xFF2563EB); // biru
  static const Color sell = Color(0xFFEA580C); // oranye
  static const Color neutral = Color(0xFF64748B);
  static const Color accent = Color(0xFF0EA5E9);
}

/// Daftar pilihan suasana hati untuk psychology journal.
const List<String> kMoodOptions = [
  'Disiplin',
  'Tenang',
  'Percaya Diri',
  'Ragu',
  'Cemas',
  'Serakah',
  'Takut',
  'Frustrasi',
  'Balas Dendam',
];

/// Daftar strategi umum (bisa diisi manual).
const List<String> kStrategyOptions = [
  'Breakout',
  'Pullback',
  'Supply & Demand',
  'Support & Resistance',
  'Trend Following',
  'Trendline',
  'Price Action',
  'News',
  'Scalping',
  'Swing',
];

/// Emosi saat trading.
const List<String> kEmotionOptions = [
  'Netral',
  'Percaya Diri',
  'Ragu',
  'Cemas',
  'Serakah',
  'Takut',
  'FOMO',
  'Revenge Trading',
];

/// Nilai default pengaturan.
const double kDefaultContractSize = 100000; // 1 lot standar forex
const double kDefaultAccountBalance = 10000;
const double kDefaultRiskPercent = 1.0;

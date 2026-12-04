import 'package:flutter/material.dart';

import '../core/formatters.dart';

/// Menampilkan nilai P/L dengan warna hijau/merah dan tanda +/-.
class PnlText extends StatelessWidget {
  final double value;
  final String currency;
  final double fontSize;
  final FontWeight fontWeight;
  final bool showSign;

  const PnlText({
    super.key,
    required this.value,
    this.currency = '\$',
    this.fontSize = 14,
    this.fontWeight = FontWeight.w600,
    this.showSign = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = value > 0
        ? const Color(0xFF16A34A)
        : value < 0
            ? const Color(0xFFDC2626)
            : Theme.of(context).colorScheme.onSurfaceVariant;
    final text = showSign
        ? Fmt.signedMoney(value, symbol: currency)
        : Fmt.money(value, symbol: currency);
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),
    );
  }
}

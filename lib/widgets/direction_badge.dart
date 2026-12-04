import 'package:flutter/material.dart';

import '../core/constants.dart';

/// Badge kecil untuk arah BUY / SELL.
class DirectionBadge extends StatelessWidget {
  final String direction;
  final bool compact;

  const DirectionBadge({super.key, required this.direction, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final isBuy = direction == TradeDirection.buy;
    final color = isBuy ? AppColors.buy : AppColors.sell;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        direction,
        style: TextStyle(
          color: color,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

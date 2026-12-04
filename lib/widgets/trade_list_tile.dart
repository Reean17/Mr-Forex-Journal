import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../data/models/trade.dart';
import 'direction_badge.dart';
import 'pnl_text.dart';

/// Baris daftar trade.
class TradeListTile extends StatelessWidget {
  final Trade trade;
  final String currency;
  final VoidCallback? onTap;

  const TradeListTile({
    super.key,
    required this.trade,
    this.currency = '\$',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      trade.symbol,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    DirectionBadge(direction: trade.direction, compact: true),
                    if (trade.isOpen) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: scheme.primary.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'OPEN',
                          style: TextStyle(
                            fontSize: 9,
                            color: scheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${Fmt.dateTime(trade.entryTime)}  •  ${Fmt.number(trade.lotSize)} lot',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                PnlText(
                  value: trade.pnl,
                  currency: currency,
                  fontSize: 15,
                ),
                const SizedBox(height: 4),
                Text(
                  trade.isOpen
                      ? 'Mengambang'
                      : 'Entry ${Fmt.number(trade.entryPrice)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

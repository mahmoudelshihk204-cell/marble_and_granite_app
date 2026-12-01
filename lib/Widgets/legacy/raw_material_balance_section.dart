import 'package:flutter/material.dart';

class RawMaterialBalanceSection extends StatelessWidget {
  final double? balance;

  const RawMaterialBalanceSection({super.key, required this.balance});

  static const goldColor = Color(0xffC5A46D);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.inventory_2_outlined, color: goldColor, size: 28),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Raw Material Balance',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
              ),
            ),
            Text(
              balance?.toStringAsFixed(3) ?? '--',
              style: const TextStyle(
                color: goldColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

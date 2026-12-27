import 'package:material_ui/material_ui.dart';

import '../models/cargo.dart';
import '../core/theme.dart';
import '../core/formatters.dart';
import 'status_badge.dart';

class CargoCard extends StatelessWidget {
  final Cargo cargo;
  const CargoCard({super.key, required this.cargo});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFECE9F2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.lavender,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cargo.trackingCode,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        cargo.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF766E82)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.primary),
              ],
            ),
            const Divider(height: 26),
            Row(
              children: [
                Flexible(child: StatusBadge(status: cargo.status)),
                const SizedBox(width: 10),
                const Spacer(),
                Text(
                  cargo.price == null
                      ? 'Тооцоогүй'
                      : Formatters.money(cargo.price!),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (cargo.weight != null) ...[
              const SizedBox(height: 10),
              Text(
                'Жин: ${cargo.weight} кг',
                style: const TextStyle(
                  color: Color(0xFF766E82),
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

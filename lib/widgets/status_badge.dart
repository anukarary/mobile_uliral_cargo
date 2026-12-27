import 'package:material_ui/material_ui.dart';
import '../models/cargo_status.dart';

class StatusBadge extends StatelessWidget {
  final CargoStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (status) {
      CargoStatus.registered =>
        (const Color(0xFFEDE9FE), const Color(0xFF5B21B6), Icons.receipt_long),
      CargoStatus.warehouse =>
        (const Color(0xFFFFEDD5), const Color(0xFF9A3412), Icons.inventory_2_outlined),
      CargoStatus.inTransit =>
        (const Color(0xFFDBEAFE), const Color(0xFF1D4ED8), Icons.local_shipping_outlined),
      CargoStatus.arrived =>
        (const Color(0xFFE0E7FF), const Color(0xFF4338CA), Icons.location_on_outlined),
      CargoStatus.delivered =>
        (const Color(0xFFDCFCE7), const Color(0xFF166534), Icons.check_circle_outline),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: foreground, size: 15),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              status.label,
              style: TextStyle(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

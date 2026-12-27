import 'package:material_ui/material_ui.dart';
import '../core/app_mode.dart';
import '../core/theme.dart';

class ModeBadge extends StatelessWidget {
  final DataMode mode;
  const ModeBadge({super.key, required this.mode});

  @override
  Widget build(BuildContext context) {
    final local = mode == DataMode.local;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.lavender,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            local ? Icons.storage : Icons.cloud_outlined,
            color: AppTheme.darkPurple,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            local ? 'Local SQLite' : 'Firebase',
            style: const TextStyle(
              color: AppTheme.darkPurple,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../models/cargo.dart';
import '../models/cargo_history.dart';
import '../models/cargo_status.dart';
import '../providers/cargo_provider.dart';

class CargoDetailScreen extends StatefulWidget {
  final String cargoId;

  const CargoDetailScreen({
    super.key,
    required this.cargoId,
  });

  @override
  State<CargoDetailScreen> createState() =>
      _CargoDetailScreenState();
}

class _CargoDetailScreenState extends State<CargoDetailScreen> {
  late Future<({Cargo cargo, List<CargoHistory> history})> _detail;

  @override
  void initState() {
    super.initState();

    _detail = context
        .read<CargoProvider>()
        .getCargoDetail(widget.cargoId);
  }

  void _reload() {
    setState(() {
      _detail = context
          .read<CargoProvider>()
          .getCargoDetail(widget.cargoId);
    });
  }

  Future<void> _editCargo() async {
    final updated = await context.push<bool>(
      '/customer/cargo/${widget.cargoId}/edit',
    );

    if (mounted && updated == true) {
      _reload();
    }
  }

  Future<void> _deleteCargo() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ачаа устгах'),
          content: const Text(
            'Та энэ ачааг устгахдаа итгэлтэй байна уу?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Болих'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Устгах',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    final provider = context.read<CargoProvider>();

    final success = await provider.deleteCargo(widget.cargoId);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ачаа устгагдлаа'),
        ),
      );

      context.go('/customer');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.actionError ?? 'Ачааг устгаж чадсангүй',
          ),
        ),
      );

      _reload();
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    String pad(int number) => number.toString().padLeft(2, '0');

    return '${local.year}.${pad(local.month)}.${pad(local.day)} '
        '${pad(local.hour)}:${pad(local.minute)}';
  }

  Widget _historyStep(
    CargoStatus status,
    List<CargoHistory> history,
  ) {
    CargoHistory? event;

    for (final item in history) {
      if (item.status == status) {
        event = item;
        break;
      }
    }

    final completed = event != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: completed
                ? AppTheme.primary
                : Colors.grey.shade200,
            child: Icon(
              completed ? Icons.check : Icons.schedule,
              color: completed ? Colors.white : Colors.grey,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: completed
                        ? AppTheme.darkPurple
                        : Colors.grey,
                  ),
                ),
                Text(
                  event == null
                      ? 'Хүлээгдэж байна'
                      : _formatDate(event.changedAt),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(
    IconData icon,
    String label,
    String value,
  ) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.primary),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CargoProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ачааны мэдээлэл'),
        actions: [
          IconButton(
            onPressed: provider.isSaving ? null : _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: FutureBuilder<
          ({Cargo cargo, List<CargoHistory> history})>(
        future: _detail,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Мэдээлэл ачаалж чадсангүй'),
                  TextButton(
                    onPressed: _reload,
                    child: const Text('Дахин оролдох'),
                  ),
                ],
              ),
            );
          }

          final cargo = snapshot.data!.cargo;
          final history = snapshot.data!.history;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.darkPurple,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Трак код',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      cargo.trackingCode,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 25,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      cargo.description,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      label: Text(cargo.status.label),
                      backgroundColor: AppTheme.lavender,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: _infoCard(
                      Icons.scale_outlined,
                      'Жин',
                      cargo.weight == null
                          ? 'Тодорхойгүй'
                          : '${cargo.weight} кг',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _infoCard(
                      Icons.payments_outlined,
                      'Төлбөр',
                      cargo.price == null
                          ? 'Тооцоогүй'
                          : '${cargo.price}₮',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'Тээвэрлэлтийн явц',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                color: Colors.white,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (final status in CargoStatus.values)
                        _historyStep(status, history),
                    ],
                  ),
                ),
              ),

              if (cargo.status == CargoStatus.registered) ...[
                const SizedBox(height: 20),

                OutlinedButton.icon(
                  onPressed: provider.isSaving ? null : _editCargo,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Ачаа засах'),
                ),

                const SizedBox(height: 10),

                OutlinedButton.icon(
                  onPressed: provider.isSaving ? null : _deleteCargo,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Ачаа устгах'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
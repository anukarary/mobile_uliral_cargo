import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/tariff.dart';
import '../core/cargo_rules.dart';
import '../models/admin_cargo.dart';
import '../models/cargo_status.dart';
import '../models/cargo_history.dart';
import '../providers/admin_provider.dart';

class AdminCargoDetailScreen extends StatefulWidget {
  final String cargoId;

  const AdminCargoDetailScreen({
    super.key,
    required this.cargoId,
  });

  @override
  State<AdminCargoDetailScreen> createState() =>
      _AdminCargoDetailScreenState();
}

class _AdminCargoDetailScreenState
    extends State<AdminCargoDetailScreen> {
  static const primary = Color(0xFF7C3AED);
  static const darkPurple = Color(0xFF2E1065);
  static const lavender = Color(0xFFEDE9FE);

  final _weightController = TextEditingController();

  late Future<({
    AdminCargo item,
    List<CargoHistory> history,
  })> _detail;

  @override
  void initState() {
    super.initState();
    _detail = context
        .read<AdminProvider>()
        .getCargoDetail(widget.cargoId);
  }

  void _reload() {
    setState(() {
      _detail = context
          .read<AdminProvider>()
          .getCargoDetail(widget.cargoId);
    });
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _saveWeight() async {
    final weight = double.tryParse(
      _weightController.text.trim().replaceAll(',', '.'),
    );

    if (weight == null || !Tariff.isValidWeight(weight)) {
      _message('Жинг зөв оруулна уу. 0 < жин ≤ 1000 кг');
      return;
    }

    final provider = context.read<AdminProvider>();

    final success = await provider.weighCargo(
      widget.cargoId,
      weight,
    );

    if (!mounted) return;

    if (success) {
      _weightController.clear();
      _message('Жин болон үнэ амжилттай хадгалагдлаа.');
      _reload();
    } else {
      _message(
        provider.actionError ?? 'Алдаа гарлаа.',
      );
    }
  }

  Future<void> _advanceStatus(CargoStatus current) async {
    final next = CargoRules.nextStatus(current);

    if (next == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Төлөв өөрчлөх'),
        content: Text(
          'Ачааны төлөвийг "${next.label}" '
          'болгох уу?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Цуцлах'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Баталгаажуулах'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<AdminProvider>();

    final success = await provider.advanceStatus(
      widget.cargoId,
      current,
    );

    if (!mounted) return;

    if (success) {
      _message('Төлөв амжилттай өөрчлөгдлөө.');
      _reload();
    } else {
      _message(
        provider.actionError ?? 'Алдаа гарлаа.',
      );
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),

      appBar: AppBar(
        title: const Text('Ачаа удирдах'),
        actions: [
          IconButton(
            onPressed: provider.isSaving ? null : _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: FutureBuilder(
        future: _detail,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _reload,
                    child: const Text('Дахин оролдох'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Ачаа олдсонгүй.'),
            );
          }

          final detail = snapshot.data!;
          final item = detail.item;
          final cargo = item.cargo;

          final canAdvance = CargoRules.canAdvance(
            cargo.status,
            cargo.weight,
          ) &&
              (cargo.status != CargoStatus.warehouse ||
                  cargo.price != null);

          final next = CargoRules.nextStatus(cargo.status);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _infoCard(item),

              const SizedBox(height: 16),

              _priceCard(item),

              const SizedBox(height: 16),

              if (CargoRules.canWeigh(cargo.status))
                _weightCard(provider),

              if (cargo.status == CargoStatus.warehouse &&
                  cargo.weight == null)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Ачааг жинлэсний дараа төлөвийг '
                    'урагшлуулах боломжтой.',
                    style: TextStyle(
                      color: Colors.deepOrange,
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              if (next != null)
                FilledButton.icon(
                  onPressed: canAdvance && !provider.isSaving
                      ? () => _advanceStatus(cargo.status)
                      : null,
                  icon: const Icon(Icons.arrow_forward),
                  label: Text('${next.label} болгох'),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Ачаа амжилттай олгогдсон.',
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              const Text(
                'Төлөвийн түүх',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              _historyCard(detail.history),
            ],
          );
        },
      ),
    );
  }

  Widget _infoCard(AdminCargo item) {
    final cargo = item.cargo;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [darkPurple, primary],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            color: Colors.white,
            size: 34,
          ),

          const SizedBox(height: 14),

          Text(
            cargo.trackingCode,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            cargo.description,
            style: const TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 16),

          Text(
            'Эзэмшигч: ${item.ownerName}',
            style: const TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 6),

          Text(
            'Утас: ${item.ownerPhone}',
            style: const TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              cargo.status.label,
              style: const TextStyle(color: darkPurple),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceCard(AdminCargo item) {
    final cargo = item.cargo;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: _value(
              'Ачааны жин',
              cargo.weight == null
                  ? 'Жинлээгүй'
                  : '${cargo.weight} кг',
            ),
          ),
          Expanded(
            child: _value(
              'Төлбөр',
              cargo.price == null
                  ? 'Тооцоогүй'
                  : '${cargo.price}₮',
            ),
          ),
        ],
      ),
    );
  }

  Widget _value(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: darkPurple,
          ),
        ),
      ],
    );
  }

  Widget _weightCard(AdminProvider provider) {
    final weight = double.tryParse(
      _weightController.text.replaceAll(',', '.'),
    );

    final valid =
        weight != null && Tariff.isValidWeight(weight);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ачаа жинлэх',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Тариф: ${Tariff.rate}₮ / кг',
            style: const TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: _weightController,
            enabled: !provider.isSaving,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Ачааны жин',
              suffixText: 'кг',
              prefixIcon: Icon(Icons.scale_outlined),
            ),
          ),

          const SizedBox(height: 12),

          if (valid)
            Text(
              'Тооцоолсон үнэ: ${Tariff.calculate(weight)}₮',
              style: const TextStyle(
                color: primary,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: valid && !provider.isSaving
                  ? _saveWeight
                  : null,
              child: const Text('Жин хадгалах'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyCard(List<CargoHistory> history) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: CargoStatus.values.map((status) {
          DateTime? changedAt;

          for (final event in history) {
            if (event.status == status) {
              changedAt = event.changedAt;
              break;
            }
          }

          final completed = changedAt != null;

          return ListTile(
            leading: Icon(
              completed
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: completed ? primary : Colors.grey,
            ),
            title: Text(status.label),
            subtitle: Text(
              changedAt == null
                  ? 'Хүлээгдэж байна'
                  : changedAt
                      .toLocal()
                      .toString()
                      .substring(0, 16),
            ),
          );
        }).toList(),
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../providers/admin_provider.dart';
import '../models/admin_cargo.dart';
import '../models/cargo_status.dart';
import '../core/tariff.dart';
import '../core/formatters.dart';
import '../widgets/mode_badge.dart';
import '../widgets/status_badge.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static const primary = Color(0xFF7C3AED);
  static const darkPurple = Color(0xFF2E1065);
  static const lavender = Color(0xFFEDE9FE);
  static const background = Color(0xFFF8F7FC);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'CargoFlow Admin',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Шинэчлэх',
            onPressed: provider.isLoading
                ? null
                : provider.loadCargos,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Гарах',
            onPressed: () {
              context.read<AuthProvider>().logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AdminProvider provider,
  ) {
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(provider.error!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: provider.loadCargos,
              child: const Text('Дахин оролдох'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadCargos,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Админ самбар',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Ачааны бүртгэл, жин болон төлөв удирдах',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: ModeBadge(mode: context.watch<AuthProvider>().mode),
          ),
          const SizedBox(height: 18),

          _summaryCard(provider),

          const SizedBox(height: 24),

          const Text(
            'Ачааны төлөв',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _statusFilters(provider),

          const SizedBox(height: 20),

          TextField(
            controller: _search,
            onChanged: provider.setSearch,
            decoration: const InputDecoration(
              hintText: 'Tracking код, нэр, утас...',
              prefixIcon: Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ачааны жагсаалт',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${provider.filteredCargos.length} ачаа',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (provider.filteredCargos.isEmpty)
            _emptyView()
          else
            ...provider.filteredCargos.map(
              (item) => InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  context.push(
                    '/admin/cargo/${item.cargo.id}',
                  );
                },
                child: _cargoCard(item),
              ),
            ),
        ],
      ),
    );
  }

  // Нийт ачааны тоо болон тариф
  Widget _summaryCard(AdminProvider provider) {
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
          const Text(
            'Нийт бүртгэлтэй ачаа',
            style: TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${provider.totalCount}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(
                Icons.inventory_2_outlined,
                color: Colors.white70,
                size: 42,
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            'Карго тариф: ${Tariff.rate}₮ / кг',
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  // Төлөвөөр шүүх
  Widget _statusFilters(AdminProvider provider) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(
            'Бүгд (${provider.totalCount})',
          ),
          selected: provider.filter == null,
          selectedColor: lavender,
          onSelected: (_) => provider.setFilter(null),
        ),

        ...CargoStatus.values.map((status) {
          return ChoiceChip(
            label: Text(
              '${status.label} '
              '(${provider.countByStatus(status)})',
            ),
            selected: provider.filter == status,
            selectedColor: lavender,
            onSelected: (selected) {
              provider.setFilter(
                selected ? status : null,
              );
            },
          );
        }),
      ],
    );
  }

  // Ачааны мэдээллийн карт
  Widget _cargoCard(AdminCargo item) {
    final cargo = item.cargo;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: primary,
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      cargo.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right,
                color: primary,
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(item.ownerName),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(item.ownerPhone),
            ],
          ),

          const Divider(height: 28),

          Row(
            children: [
              Flexible(child: StatusBadge(status: cargo.status)),
              const SizedBox(width: 8),
              const Spacer(),

              Text(
                cargo.price == null
                    ? 'Тооцоогүй'
                    : Formatters.money(cargo.price!),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Ачаа олдоогүй үед
  Widget _emptyView() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 60,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text('Ачаа олдсонгүй'),
        ],
      ),
    );
  }
}
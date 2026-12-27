import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../core/formatters.dart';
import '../widgets/mode_badge.dart';
import '../providers/auth_provider.dart';
import '../providers/cargo_provider.dart';
import '../widgets/cargo_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cargo = context.watch<CargoProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CargoFlow',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.darkPurple,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Шинэчлэх',
            onPressed: cargo.isLoading ? null : cargo.loadCargos,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Гарах / горим солих',
            onPressed: auth.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/customer/new'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),

      body: RefreshIndicator(
        onRefresh: cargo.loadCargos,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Text(
              'Сайн байна уу, ${auth.user?.name ?? ''}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: ModeBadge(mode: auth.mode),
            ),
            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppTheme.darkPurple,
                    AppTheme.primary,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Нийт төлөх дүн',
                    style: TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    cargo.isLoading || cargo.error != null
                        ? '—'
                        : Formatters.money(cargo.totalPrice),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    cargo.isLoading || cargo.error != null
                        ? 'Ачааны мэдээлэл'
                        : '${cargo.activeCount} идэвхтэй ачаа',
                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Миний ачаа',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            if (cargo.isLoading)
              const Center(
                child: CircularProgressIndicator(),
              )
            else if (cargo.error != null)
              Column(
                children: [
                  Text(cargo.error!),
                  TextButton(
                    onPressed: cargo.loadCargos,
                    child: const Text('Дахин оролдох'),
                  ),
                ],
              )
            else if (cargo.cargos.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 64,
                        color: AppTheme.primary,
                      ),
                      SizedBox(height: 16),
                      Text('Одоогоор ачаа байхгүй байна'),
                    ],
                  ),
                ),
              )
            else
              ...cargo.cargos.map(
                (item) => InkWell(
                  onTap: () => context.push(
                    '/customer/cargo/${item.id}',
                  ),
                  borderRadius: BorderRadius.circular(18),
                  child: CargoCard(cargo: item),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
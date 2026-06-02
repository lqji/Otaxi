import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/delivery_provider.dart';
import '../../models/delivery_task.dart';
import '../../core/theme.dart';
import '../../services/supabase_service.dart';

class BusinessDashboardScreen extends StatelessWidget {
  const BusinessDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = SupabaseService.getBusinessProfile();
    final businessName = profile?['name'] ?? 'Business';

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('$businessName Dashboard'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.map),
              onPressed: () => context.go('/business/tracking'),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.add),
              onPressed: () => context.go('/business/create'),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              child: const Icon(CupertinoIcons.gear_alt_fill),
              onPressed: () => context.go('/business/settings'),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: Consumer<DeliveryProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CupertinoActivityIndicator());
            }
            if (provider.errorMessage != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(CupertinoIcons.exclamationmark_triangle, size: 64, color: CupertinoColors.systemRed),
                    const SizedBox(height: 16),
                    Text(provider.errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: CupertinoColors.systemGrey)),
                    const SizedBox(height: 24),
                    CupertinoButton.filled(
                      onPressed: () => provider.loadTasks(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }
            final tasks = provider.allTasks;
            if (tasks.isEmpty) {
              return const Center(child: Text('No deliveries yet.'));
            }
            return ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: CupertinoColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Color(0x11000000), blurRadius: 10)],
                    ),
                    child: CupertinoListTile(
                      padding: const EdgeInsets.all(16),
                      title: Text('Task: ${task.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('To: ${task.dropoffAddress}'),
                            const SizedBox(height: 8),
                            _buildStatusBadge(task.status),
                          ],
                        ),
                      ),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () {},
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusBadge(DeliveryStatus status) {
    Color bg;
    Color fg;
    switch (status) {
      case DeliveryStatus.pending:
        bg = CupertinoColors.systemOrange.withOpacity(0.2);
        fg = CupertinoColors.systemOrange;
        break;
      case DeliveryStatus.assigned:
        bg = CupertinoColors.systemBlue.withOpacity(0.2);
        fg = CupertinoColors.systemBlue;
        break;
      case DeliveryStatus.inTransit:
        bg = CupertinoColors.systemPurple.withOpacity(0.2);
        fg = CupertinoColors.systemPurple;
        break;
      case DeliveryStatus.delivered:
        bg = CupertinoColors.systemGreen.withOpacity(0.2);
        fg = CupertinoColors.systemGreen;
        break;
      case DeliveryStatus.failed:
        bg = CupertinoColors.systemRed.withOpacity(0.2);
        fg = CupertinoColors.systemRed;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(status.name.toUpperCase(), style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}

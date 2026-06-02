import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:go_router/go_router.dart';
import '../../providers/delivery_provider.dart';
import '../../services/supabase_service.dart';
import '../../models/delivery_task.dart';

class DriverTaskListScreen extends StatefulWidget {
  const DriverTaskListScreen({super.key});

  @override
  State<DriverTaskListScreen> createState() => _DriverTaskListScreenState();
}

class _DriverTaskListScreenState extends State<DriverTaskListScreen> {
  int _selectedSegment = 0; // 0 = Available, 1 = My Deliveries
  
  String get _currentDriverId => SupabaseService.currentUser?.id ?? 'unknown';

  @override
  void initState() {
    super.initState();
    // Refresh tasks when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeliveryProvider>().loadTasks();
    });
  }

  void _acceptTask(String taskId) async {
    try {
      await context.read<DeliveryProvider>().assignDriver(taskId, _currentDriverId);
      if (mounted) {
        setState(() {
          _selectedSegment = 1; // Switch to "My Deliveries"
        });
      }
    } catch (e) {
      // In a real app, show error dialog
      print('Failed to accept task: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.gear_alt_fill),
          onPressed: () => context.go('/driver/settings'),
        ),
        middle: CupertinoSlidingSegmentedControl<int>(
          groupValue: _selectedSegment,
          children: const {
            0: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Available')),
            1: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Deliveries')),
            2: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Wallet')),
          },
          onValueChanged: (value) {
            if (value != null) {
              setState(() => _selectedSegment = value);
            }
          },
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
            
            if (_selectedSegment == 2) {
              return _buildWalletView();
            }

            final List<DeliveryTask> tasks = _selectedSegment == 0 
                ? provider.getAvailableTasks() 
                : provider.getTasksForDriver(_currentDriverId);

            if (tasks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _selectedSegment == 0 ? CupertinoIcons.search : CupertinoIcons.checkmark_seal_fill,
                      size: 80,
                      color: CupertinoColors.systemGrey4,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedSegment == 0 ? 'No new deliveries in your area.' : 'You have no active deliveries.',
                      style: const TextStyle(color: CupertinoColors.systemGrey),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.only(top: 16, bottom: 32),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: CupertinoColors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: CupertinoColors.systemGrey.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('ID: ${task.id.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold, color: CupertinoColors.systemGrey)),
                              _buildStatusBadge(task.status),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Addresses
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(CupertinoIcons.location_solid, color: CupertinoColors.systemBlue, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('PICKUP', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: CupertinoColors.systemGrey2)),
                                    Text(task.pickupAddress, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 9.0, top: 4, bottom: 4),
                            child: Icon(CupertinoIcons.ellipsis_vertical, color: CupertinoColors.systemGrey4, size: 20),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(CupertinoIcons.flag_fill, color: CupertinoColors.systemRed, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('DROPOFF', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: CupertinoColors.systemGrey2)),
                                    Text(task.dropoffAddress, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 16),
                          Container(height: 1, color: CupertinoColors.systemGrey5),
                          const SizedBox(height: 16),

                          // Package Details
                          Row(
                            children: [
                              const Icon(CupertinoIcons.cube_box, color: CupertinoColors.systemGrey, size: 16),
                              const SizedBox(width: 8),
                              Text('${task.size.name} • ${task.weightKg} kg', style: const TextStyle(color: CupertinoColors.systemGrey, fontSize: 13)),
                            ],
                          ),
                          
                          const SizedBox(height: 16),

                          // Action Buttons
                          if (_selectedSegment == 0)
                            SizedBox(
                              width: double.infinity,
                              child: CupertinoButton.filled(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                onPressed: () => _acceptTask(task.id),
                                child: const Text('Accept Delivery', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            )
                          else
                            SizedBox(
                              width: double.infinity,
                              child: CupertinoButton(
                                color: CupertinoColors.systemBlue.withOpacity(0.1),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                onPressed: () => context.go('/driver/task/${task.id}'),
                                child: const Text('Start Navigation', style: TextStyle(fontWeight: FontWeight.bold, color: CupertinoColors.systemBlue)),
                              ),
                            ),
                        ],
                      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(status.name.toUpperCase(), style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildWalletView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: CupertinoColors.systemGreen,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(color: CupertinoColors.systemGreen.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Available Balance', style: TextStyle(color: CupertinoColors.white, fontSize: 16)),
              SizedBox(height: 8),
              Text('\$450.00', style: TextStyle(color: CupertinoColors.white, fontSize: 40, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              Text('Cash on Delivery (COD) Collected: \$120.00', style: TextStyle(color: CupertinoColors.white, fontSize: 14)),
            ],
          ),
        ),
        const SizedBox(height: 32),
        const Text('RECENT EARNINGS', style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(color: CupertinoColors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              _buildTransactionTile('Delivery #882A', '\$12.50', 'Today, 2:30 PM'),
              Container(height: 1, color: CupertinoColors.systemGrey6),
              _buildTransactionTile('Delivery #991B', '\$8.00', 'Today, 1:15 PM'),
              Container(height: 1, color: CupertinoColors.systemGrey6),
              _buildTransactionTile('Delivery #772C', '\$15.20', 'Yesterday, 4:00 PM'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionTile(String title, String amount, String subtitle) {
    return CupertinoListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: CupertinoColors.systemGrey)),
      trailing: Text(amount, style: const TextStyle(color: CupertinoColors.systemGreen, fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import '../../services/supabase_service.dart';
import '../../core/error_handler.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedSegment = 0; // 0 = Businesses, 1 = Drivers
  List<Map<String, dynamic>> _businesses = [];
  List<Map<String, dynamic>> _drivers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final bResp = await SupabaseService.client
          .from('business_profiles')
          .select()
          .eq('status', 'pending');
      
      final dResp = await SupabaseService.client
          .from('driver_profiles')
          .select()
          .eq('status', 'pending');

      if (mounted) {
        setState(() {
          _businesses = List<Map<String, dynamic>>.from(bResp);
          _drivers = List<Map<String, dynamic>>.from(dResp);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error fetching admin data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateStatus(String table, String id, String status) async {
    try {
      await SupabaseService.client
          .from(table)
          .update({'status': status})
          .eq('id', id);
      
      // Refresh list
      _fetchData();
    } catch (e) {
      final msg = ErrorHandler.mapException(e);
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: const Text('Error'),
            content: Text(msg),
            actions: [
              CupertinoDialogAction(child: const Text('OK'), onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        );
      }
    }
  }

  Future<void> _logout() async {
    await SupabaseService.signOut();
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground,
      navigationBar: CupertinoNavigationBar(
        middle: CupertinoSlidingSegmentedControl<int>(
          groupValue: _selectedSegment,
          children: const {
            0: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Businesses')),
            1: Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Drivers')),
          },
          onValueChanged: (v) {
            if (v != null) setState(() => _selectedSegment = v);
          },
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _logout,
          child: const Text('Log Out', style: TextStyle(color: CupertinoColors.destructiveRed)),
        ),
      ),
      child: SafeArea(
        child: _isLoading
            ? const Center(child: CupertinoActivityIndicator())
            : _buildList(),
      ),
    );
  }

  Widget _buildList() {
    final list = _selectedSegment == 0 ? _businesses : _drivers;
    final tableName = _selectedSegment == 0 ? 'business_profiles' : 'driver_profiles';

    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(CupertinoIcons.checkmark_seal_fill, size: 80, color: CupertinoColors.systemGrey4),
            const SizedBox(height: 16),
            Text('No pending ${_selectedSegment == 0 ? 'businesses' : 'drivers'}', style: const TextStyle(color: CupertinoColors.systemGrey)),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            decoration: BoxDecoration(
              color: CupertinoColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['name'] ?? 'Unknown', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Phone: ${item['phone'] ?? 'N/A'}', style: const TextStyle(color: CupertinoColors.systemGrey)),
                  if (_selectedSegment == 0) ...[
                    Text('Type: ${item['type'] ?? 'N/A'}', style: const TextStyle(color: CupertinoColors.systemGrey)),
                  ] else ...[
                    Text('Vehicle: ${item['vehicle_type'] ?? 'N/A'}', style: const TextStyle(color: CupertinoColors.systemGrey)),
                    Text('License: ${item['license_plate'] ?? 'N/A'}', style: const TextStyle(color: CupertinoColors.systemGrey)),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CupertinoButton(
                          color: CupertinoColors.systemGreen,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: const Text('Approve'),
                          onPressed: () => _updateStatus(tableName, item['id'], 'approved'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CupertinoButton(
                          color: CupertinoColors.destructiveRed,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: const Text('Reject'),
                          onPressed: () => _updateStatus(tableName, item['id'], 'rejected'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

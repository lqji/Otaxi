import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/delivery_task.dart';
import '../services/supabase_service.dart';
import '../core/error_handler.dart';

class DeliveryProvider extends ChangeNotifier {
  List<DeliveryTask> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  List<DeliveryTask> get allTasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  DeliveryProvider() {
    loadTasks();
  }

  RealtimeChannel? _subscription;

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await SupabaseService.fetchAllTasks();
      
      // Setup Realtime
      _subscription?.unsubscribe();
      _subscription = SupabaseService.client
          .channel('public:delivery_tasks')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'delivery_tasks',
            callback: (payload) async {
              _tasks = await SupabaseService.fetchAllTasks();
              notifyListeners();
            },
          )
          .subscribe();
          
    } catch (e) {
      _errorMessage = ErrorHandler.mapException(e);
      _tasks = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.unsubscribe();
    super.dispose();
  }

  List<DeliveryTask> getTasksForDriver(String driverId) {
    return _tasks.where((t) => t.driverId == driverId).toList();
  }

  List<DeliveryTask> getAvailableTasks() {
    return _tasks.where((t) => t.driverId == null && t.status == DeliveryStatus.pending).toList();
  }

  Future<void> addTask(DeliveryTask task) async {
    await SupabaseService.saveTask(task);
    await loadTasks(); // refresh
  }

  Future<void> assignDriver(String taskId, String driverId) async {
    await SupabaseService.assignDriverToTask(taskId, driverId);
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      _tasks[taskIndex].driverId = driverId;
      _tasks[taskIndex].status = DeliveryStatus.assigned;
      notifyListeners();
    }
  }

  Future<void> completeDelivery(String taskId, String signatureUrl) async {
    await SupabaseService.updateTaskStatus(taskId, DeliveryStatus.delivered, podUrl: signatureUrl);
    final taskIndex = _tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex != -1) {
      _tasks[taskIndex].status = DeliveryStatus.delivered;
      _tasks[taskIndex].proofOfDeliveryUrl = signatureUrl;
      notifyListeners();
    }
  }

  void clearTasks() {
    _tasks = [];
    _errorMessage = null;
    notifyListeners();
  }
}

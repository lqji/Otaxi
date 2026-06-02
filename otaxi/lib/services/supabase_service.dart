import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/delivery_task.dart';

class SupabaseService {
  // Supabase Configuration
  // SECURITY WARNING: Inject these via build environment variables.
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'YOUR_SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'YOUR_SUPABASE_ANON_KEY');

  static Future<void> init() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  // --- Auth Operations ---
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;
  static User? get currentUser => client.auth.currentUser;

  static Future<AuthResponse> signUp(String email, String password) async {
    return await client.auth.signUp(email: email, password: password);
  }

  static Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static Map<String, dynamic>? _currentBusinessProfile;

  // --- Business Profile Operations ---
  static Future<void> saveBusinessProfile({
    required String name,
    required String phone,
    required String type,
    required double lat,
    required double lng,
    required String address,
  }) async {
    final payload = {
      'id': currentUser?.id,
      'name': name,
      'phone': phone,
      'type': type,
      'lat': lat,
      'lng': lng,
      'address': address,
    };
    
    _currentBusinessProfile = payload;
    await client.from('business_profiles').upsert(payload);
  }

  static Map<String, dynamic>? _currentAdminProfile;
  static Map<String, dynamic>? _currentCustomerProfile;
  static Map<String, dynamic>? _currentDriverProfile;

  static Map<String, dynamic>? getAdminProfile() => _currentAdminProfile;
  static Map<String, dynamic>? getBusinessProfile() => _currentBusinessProfile;
  static Map<String, dynamic>? getDriverProfile() => _currentDriverProfile;
  static Map<String, dynamic>? getCustomerProfile() => _currentCustomerProfile;

  static Future<void> fetchMyProfile() async {
    final uid = currentUser?.id;
    if (uid == null) return;
    _currentAdminProfile = null;
    _currentCustomerProfile = null;

    try {
      final aData = await client.from('admin_profiles').select().eq('id', uid).maybeSingle();
      if (aData != null) _currentAdminProfile = aData;
    } catch (_) {}

    try {
      final cData = await client.from('customer_profiles').select().eq('id', uid).maybeSingle();
      if (cData != null) _currentCustomerProfile = cData;
    } catch (_) {}

    try {
      // Try fetching Business Profile
      final bResp = await client
          .from('business_profiles')
          .select()
          .eq('id', currentUser!.id)
          .maybeSingle();
      if (bResp != null) {
        _currentBusinessProfile = bResp;
        return;
      }

      // If not business, try fetching Driver Profile
      final dResp = await client
          .from('driver_profiles')
          .select()
          .eq('id', currentUser!.id)
          .maybeSingle();
      if (dResp != null) {
        _currentDriverProfile = dResp;
      }
    } catch (e) {
      print('Error fetching profile: $e');
    }
  }

  static Future<void> saveDriverProfile({
    required String name,
    required String phone,
    required String vehicleType,
    required String licensePlate,
  }) async {
    final payload = {
      'id': currentUser!.id,
      'name': name,
      'phone': phone,
      'vehicle_type': vehicleType,
      'license_plate': licensePlate,
    };
    await client.from('driver_profiles').upsert(payload);
    _currentDriverProfile = payload;
  }

  static Future<void> saveInspection({
    required bool tirePressureOk,
    required double fuelLevel,
    required bool damageReported,
    required String? photoPath,
  }) async {
    // In a real app, upload photoPath to Supabase Storage and get URL
    final payload = {
      'driver_id': currentUser!.id,
      'tire_pressure_ok': tirePressureOk,
      'fuel_level': fuelLevel,
      'damage_reported': damageReported,
      // 'vehicle_id': ... (assuming fetched from driver_profile in real app)
      'photo_url': photoPath,
    };
    await client.from('inspections').insert(payload);
  }

  // --- Delivery Task Operations ---
  static Future<void> saveTask(DeliveryTask task) async {
    try {
      final payload = {
        'business_id': currentUser?.id,
        'pickup_address': task.pickupAddress,
        'dropoff_address': task.dropoffAddress,
        'recipient_phone': task.recipientPhone,
        'size': task.size.name,
        'weight_kg': task.weightKg,
        'special_instructions': task.specialInstructions,
        'status': task.status.name,
      };
      if (task.driverId != null) {
        payload['driver_id'] = task.driverId!;
      }
      if (task.proofOfDeliveryUrl != null) {
        payload['proof_of_delivery_url'] = task.proofOfDeliveryUrl!;
      }
      
      await client.from('delivery_tasks').insert(payload);
    } catch (e) {
      print('Error saving task: $e');
      rethrow;
    }
  }

  static Future<List<DeliveryTask>> fetchAllTasks() async {
    final response = await client.from('delivery_tasks').select().order('created_at', ascending: false);
    
    return (response as List<dynamic>).map((row) {
      final map = row as Map<String, dynamic>;
      return DeliveryTask(
        id: map['id'],
        pickupAddress: map['pickup_address'],
        dropoffAddress: map['dropoff_address'],
        recipientPhone: map['recipient_phone'],
        driverId: map['driver_id'],
        size: ShipmentSize.values.firstWhere((e) => e.name == map['size'], orElse: () => ShipmentSize.smallBox),
        weightKg: (map['weight_kg'] as num).toDouble(),
        specialInstructions: map['special_instructions'] ?? '',
      )..status = DeliveryStatus.values.firstWhere((e) => e.name == map['status'], orElse: () => DeliveryStatus.pending)
       ..proofOfDeliveryUrl = map['proof_of_delivery_url'];
    }).toList();
  }

  static Future<void> updateTaskStatus(String id, DeliveryStatus status, {String? podUrl}) async {
    final payload = <String, dynamic>{
      'status': status.name,
    };
    if (podUrl != null) {
      payload['proof_of_delivery_url'] = podUrl;
    }
    
    await client.from('delivery_tasks').update(payload).eq('id', id);
  }

  static Future<void> assignDriverToTask(String id, String driverId) async {
    await client.from('delivery_tasks').update({
      'driver_id': driverId,
      'status': DeliveryStatus.assigned.name,
    }).eq('id', id);
  }
}

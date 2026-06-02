import 'package:hive/hive.dart';

part 'delivery_task.g.dart';

@HiveType(typeId: 3)
enum DeliveryStatus {
  @HiveField(0) pending,
  @HiveField(1) assigned,
  @HiveField(2) inTransit,
  @HiveField(3) delivered,
  @HiveField(4) failed,
}

@HiveType(typeId: 4)
enum ShipmentSize {
  @HiveField(0) smallBox,
  @HiveField(1) mediumBox,
  @HiveField(2) largePallet,
  @HiveField(3) fullTruckLoad,
}

@HiveType(typeId: 5)
class DeliveryTask extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String pickupAddress;
  @HiveField(2)
  final String dropoffAddress;
  @HiveField(3)
  final String recipientPhone;
  @HiveField(4)
  String? driverId;
  @HiveField(5)
  DeliveryStatus status;
  @HiveField(6)
  final ShipmentSize size;
  @HiveField(7)
  final double weightKg;
  @HiveField(8)
  final String? specialInstructions;
  @HiveField(9)
  String? proofOfDeliveryUrl;

  DeliveryTask({
    required this.id,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.recipientPhone,
    this.driverId,
    this.status = DeliveryStatus.pending,
    this.size = ShipmentSize.smallBox,
    this.weightKg = 1.0,
    this.specialInstructions,
    this.proofOfDeliveryUrl,
  });
}

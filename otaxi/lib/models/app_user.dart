import 'package:hive/hive.dart';

part 'app_user.g.dart';

@HiveType(typeId: 0)
enum Role {
  @HiveField(0) business,
  @HiveField(1) driver,
  @HiveField(2) unknown,
}

@HiveType(typeId: 1)
enum VehicleType {
  @HiveField(0) motorcycle,
  @HiveField(1) car,
  @HiveField(2) van,
  @HiveField(3) smallTruck,
  @HiveField(4) largeTruck,
}

@HiveType(typeId: 2)
class AppUser extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final Role role;
  @HiveField(3)
  final VehicleType? vehicleType;

  AppUser({required this.id, required this.name, required this.role, this.vehicleType});
}

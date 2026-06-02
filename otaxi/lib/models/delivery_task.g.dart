// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_task.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DeliveryTaskAdapter extends TypeAdapter<DeliveryTask> {
  @override
  final int typeId = 5;

  @override
  DeliveryTask read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DeliveryTask(
      id: fields[0] as String,
      pickupAddress: fields[1] as String,
      dropoffAddress: fields[2] as String,
      recipientPhone: fields[3] as String,
      driverId: fields[4] as String?,
      status: fields[5] as DeliveryStatus,
      size: fields[6] as ShipmentSize,
      weightKg: fields[7] as double,
      specialInstructions: fields[8] as String?,
      proofOfDeliveryUrl: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DeliveryTask obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.pickupAddress)
      ..writeByte(2)
      ..write(obj.dropoffAddress)
      ..writeByte(3)
      ..write(obj.recipientPhone)
      ..writeByte(4)
      ..write(obj.driverId)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.size)
      ..writeByte(7)
      ..write(obj.weightKg)
      ..writeByte(8)
      ..write(obj.specialInstructions)
      ..writeByte(9)
      ..write(obj.proofOfDeliveryUrl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryTaskAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DeliveryStatusAdapter extends TypeAdapter<DeliveryStatus> {
  @override
  final int typeId = 3;

  @override
  DeliveryStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DeliveryStatus.pending;
      case 1:
        return DeliveryStatus.assigned;
      case 2:
        return DeliveryStatus.inTransit;
      case 3:
        return DeliveryStatus.delivered;
      case 4:
        return DeliveryStatus.failed;
      default:
        return DeliveryStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, DeliveryStatus obj) {
    switch (obj) {
      case DeliveryStatus.pending:
        writer.writeByte(0);
        break;
      case DeliveryStatus.assigned:
        writer.writeByte(1);
        break;
      case DeliveryStatus.inTransit:
        writer.writeByte(2);
        break;
      case DeliveryStatus.delivered:
        writer.writeByte(3);
        break;
      case DeliveryStatus.failed:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ShipmentSizeAdapter extends TypeAdapter<ShipmentSize> {
  @override
  final int typeId = 4;

  @override
  ShipmentSize read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ShipmentSize.smallBox;
      case 1:
        return ShipmentSize.mediumBox;
      case 2:
        return ShipmentSize.largePallet;
      case 3:
        return ShipmentSize.fullTruckLoad;
      default:
        return ShipmentSize.smallBox;
    }
  }

  @override
  void write(BinaryWriter writer, ShipmentSize obj) {
    switch (obj) {
      case ShipmentSize.smallBox:
        writer.writeByte(0);
        break;
      case ShipmentSize.mediumBox:
        writer.writeByte(1);
        break;
      case ShipmentSize.largePallet:
        writer.writeByte(2);
        break;
      case ShipmentSize.fullTruckLoad:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShipmentSizeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

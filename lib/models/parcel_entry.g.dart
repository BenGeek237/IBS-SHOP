// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parcel_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParcelEntryAdapter extends TypeAdapter<ParcelEntry> {
  @override
  final int typeId = 2;

  @override
  ParcelEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParcelEntry(
      id: fields[0] as String,
      sender: fields[1] as String,
      receiver: fields[2] as String,
      amountToReimburse: fields[3] as double,
      dateReceived: fields[4] as DateTime,
      isDelivered: fields[5] as bool,
      isPaid: fields[6] as bool,
      description: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ParcelEntry obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.sender)
      ..writeByte(2)
      ..write(obj.receiver)
      ..writeByte(3)
      ..write(obj.amountToReimburse)
      ..writeByte(4)
      ..write(obj.dateReceived)
      ..writeByte(5)
      ..write(obj.isDelivered)
      ..writeByte(6)
      ..write(obj.isPaid)
      ..writeByte(7)
      ..write(obj.description);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParcelEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'freezer_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FreezerEntryAdapter extends TypeAdapter<FreezerEntry> {
  @override
  final int typeId = 0;

  @override
  FreezerEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FreezerEntry(
      id: fields[0] as String,
      clientName: fields[1] as String,
      weightInKg: fields[2] as double,
      totalPrice: fields[3] as double,
      depositDate: fields[4] as DateTime,
      isRetrieved: fields[5] as bool,
      isPaid: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, FreezerEntry obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.clientName)
      ..writeByte(2)
      ..write(obj.weightInKg)
      ..writeByte(3)
      ..write(obj.totalPrice)
      ..writeByte(4)
      ..write(obj.depositDate)
      ..writeByte(5)
      ..write(obj.isRetrieved)
      ..writeByte(6)
      ..write(obj.isPaid);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FreezerEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

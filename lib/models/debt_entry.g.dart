// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DebtEntryAdapter extends TypeAdapter<DebtEntry> {
  @override
  final int typeId = 3;

  @override
  DebtEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DebtEntry(
      id: fields[0] as String,
      neighborName: fields[1] as String,
      amount: fields[2] as double,
      date: fields[3] as DateTime,
      description: fields[4] as String,
      isSettled: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, DebtEntry obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.neighborName)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.isSettled);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

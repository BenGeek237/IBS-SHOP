// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SaleEntryAdapter extends TypeAdapter<SaleEntry> {
  @override
  final int typeId = 1;

  @override
  SaleEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SaleEntry(
      id: fields[0] as String,
      productName: fields[1] as String,
      price: fields[2] as double,
      date: fields[3] as DateTime,
      quantity: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SaleEntry obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productName)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.quantity);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SaleEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
